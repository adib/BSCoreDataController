//
//  BSSpeechHistoryReportTests.m
//  CommonLogicTests
//
//  Created by Sasmito Adibowo on 18/8/19.
//  Copyright © 2019 Basil Salad Software. All rights reserved.
//

#import <XCTest/XCTest.h>
#import "BSSpeechTimerDataController.h"
#import "BSSpeechHistoryLogic.h"
#import "BSSpeechHistoryReport.h"
#import "BSSpeechLog.h"
#import "BSSpeechHistoryLogic_Protected.h"

#import "SpeechReportFactory.h"

@interface BSSpeechHistoryReportTests : XCTestCase

@end

@interface BSSpeechHistoryReportTests()

@property(nonatomic,retain) NSUUID* currentTestIdentifier;

@end

@interface BSSpeechHistoryDummyAnalytics : NSObject<BSSpeechHistoryLogicAnalytics>

@end


@implementation BSSpeechHistoryReportTests

-(BSSpeechTimerDataController*) newDataController {
    NSFileManager* fm = [NSFileManager defaultManager];

    NSString* tempDir = NSTemporaryDirectory();
    NSURL* tempURL = [NSURL fileURLWithPath:tempDir];
    NSURL* dataDir = [tempURL URLByAppendingPathComponent:[_currentTestIdentifier UUIDString]];
    NSError* dirCreateError = nil;
    [fm createDirectoryAtURL:dataDir withIntermediateDirectories:YES attributes:nil error:&dirCreateError];
    XCTAssertNil(dirCreateError);
    NSURL* filePackageURL = [dataDir URLByAppendingPathComponent:@"Test.data"];
    BSSpeechTimerDataController* dataCtrl = [[BSSpeechTimerDataController alloc] initWithFilePackageURL:filePackageURL];
    XCTestExpectation* openCompleted = [self expectationWithDescription:@"Data file open completed"];
    
    [dataCtrl openWithCompletionHandler:^(BOOL success) {
        XCTAssertTrue(success);
        [openCompleted fulfill];
    }];
    [self waitForExpectations:@[openCompleted] timeout:3];
    return dataCtrl;
}

- (void)setUp {
    // Put setup code here. This method is called before the invocation of each test method in the class.
    self.currentTestIdentifier = [NSUUID new];
}

- (void)tearDown {
    // Put teardown code here. This method is called after the invocation of each test method in the class.
}

- (void)testExample {
    // This is an example of a functional test case.
    // Use XCTAssert and related functions to verify your tests produce the correct results.
}

- (void)testPerformanceExample {
    // This is an example of a performance test case.
    [self measureBlock:^{
        // Put the code you want to measure the time of here.
    }];
}

-(void) testGenerateSpeechHistoryReport {
    BSSpeechTimerDataController* ctrl = [self newDataController];
    BSSpeechHistoryLogic* logic = [[BSSpeechHistoryLogic alloc] initWithAnalytics:[BSSpeechHistoryDummyAnalytics new]];
    logic.managedObjectContext = ctrl.managedObjectContext;
    // TODO: create entries
    NSManagedObjectContext* ctx = ctrl.managedObjectContext;
    BSSpeechLog* item1 = [BSSpeechLog insertInManagedObjectContext:ctx];
    item1.timeMarkGreen = @(1);
    item1.timeMarkYellow = @(2);
    item1.timeMarkRed = @(3);
    item1.speechTypeName = @"Sample Speech";
    item1.oratorName = @"John Doe";
    item1.completed = @(YES);
    NSDate* now = [NSDate date];
    item1.startTime = [now dateByAddingTimeInterval:-11];
    item1.stopTime = [now dateByAddingTimeInterval:-10];
    [logic loadData];
    NSDictionary* reportFactories = @{
        @"csv": [BSSpeechReportFactoryCSV new],
        @"html": [BSSpeechReportFactoryHTML new]
    };

    XCTestExpectation* reportGenerated = [self expectationWithDescription:@"Speech History Report Generated"];
    [logic generateReportWithFactories:reportFactories completionHandler:^(NSDictionary<id,BSSpeechHistoryReport *> *reports, NSError *errorOrNil) {
        XCTAssertNil(errorOrNil);
        XCTAssertNotNil(reports);
        // TODO: assert data
        BSSpeechHistoryReport* reportHTML = reports[@"html"];
        XCTAssertNotNil(reportHTML);
        NSString* htmlReport = [reportHTML reportText];
        XCTAssertGreaterThan([htmlReport length], 0);

        BSSpeechHistoryReport* reportCSV = reports[@"csv"];
        XCTAssertNotNil(reportCSV);
        NSString* csvString = [reportCSV reportText];

        XCTAssertGreaterThan([csvString length], 0);
        NSArray* lines = [csvString componentsSeparatedByString:@"\n"];
        XCTAssertEqual([lines count], 4);
        [reportGenerated fulfill];
    }];
    [self waitForExpectations:@[reportGenerated] timeout:10];
}

@end


@implementation BSSpeechHistoryDummyAnalytics



- (void)recordClearSpeechHistory
{
    
}

- (void)recordGenerateReport
{

}

@end
