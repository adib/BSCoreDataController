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

@interface BSSpeechHistoryReportTests : XCTestCase

@end

@interface BSSpeechHistoryReportTests()

@property(nonatomic,retain) NSUUID* currentTestIdentifier;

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
    BSSpeechHistoryLogic* logic = ctrl.speechHistoryLogic;
    // TODO: create entries
    XCTestExpectation* reportGenerated = [self expectationWithDescription:@"Speech History Report Generated"];
    [logic generateReportWithCompletionHandler:^(BSSpeechHistoryReport *report, NSError *errorOrNil) {
        XCTAssertNil(errorOrNil);
        XCTAssertNotNil(report);
        // TODO: assert data
        [reportGenerated fulfill];
    }];
    [self waitForExpectations:@[reportGenerated] timeout:10];
    

}

@end
