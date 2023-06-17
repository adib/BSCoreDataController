//
//  BSSpeechTimerLogicTests.m
//  CommonLogicTests
//
//  Created by Sasmito Adibowo on 17/6/23.
//  Copyright © 2023 Basil Salad Software. All rights reserved.
//

#import <XCTest/XCTest.h>
#import <OCMockito/OCMockito.h>

#import "UnitTestFactories.h"

#import "BSSpeechTimerDataController.h"

#import "BSSpeechType.h"
#import "BSSpeechTimerLogic.h"
#import "BSSpeechTimerLogicTestContactAccessor.h"



@interface BSSpeechTimerLogicTests : XCTestCase

@property (nonatomic, readonly) NSUserDefaults* userDefaults;

@property (nonatomic, readonly) NSUUID* testRunIdentifier;

@property (nonatomic, readonly) BSSpeechTimerDataController* dataController;

@property (nonatomic, readonly) BSSpeechTimerLogic* speechTimerLogic;

@property (nonatomic, readonly) id<BSSpeechTimerLogicAnalytics> speechTimerLogicAnalyticsMock;

@property (nonatomic, readonly) id<BSSpeechTimerLogicAlerter> speechTimerLogicAlerterMock;

@property (nonatomic, readonly) BSSpeechTimerLogicTestContactAccessor* speechTimerLogicContactAccessor;

@end


@implementation BSSpeechTimerLogicTests


- (void)setUp
{
    // Put setup code here. This method is called before the invocation of each test method in the class.
    _testRunIdentifier = [NSUUID new];
    _userDefaults = BSCreateTestUserDefaults(self, self.testRunIdentifier);
    _dataController = BSCreateTestSpeechTimerDataController(self, self.testRunIdentifier);
    _speechTimerLogicContactAccessor = [BSSpeechTimerLogicTestContactAccessor new];
    
    // OCMockito
    _speechTimerLogicAnalyticsMock = mockProtocol(@protocol(BSSpeechTimerLogicAnalytics));
    _speechTimerLogicAlerterMock = mockProtocol(@protocol(BSSpeechTimerLogicAlerter));
    
    _speechTimerLogic = [[BSSpeechTimerLogic alloc] initWithAnalytics:self.speechTimerLogicAnalyticsMock];
    _speechTimerLogic.alerter = self.speechTimerLogicAlerterMock;
    _speechTimerLogic.managedObjectContext = self.dataController.managedObjectContext;
    _speechTimerLogic.userDefaults = self.userDefaults;
    
}

- (void)tearDown {
    // Put teardown code here. This method is called after the invocation of each test method in the class.
    _speechTimerLogicContactAccessor = nil;
    _speechTimerLogicAlerterMock = nil;
    _speechTimerLogicAnalyticsMock = nil;
    _speechTimerLogic = nil;
    _userDefaults = nil;
    _dataController = nil;
    _testRunIdentifier = nil;
}


-(BSSpeechType*) createSpeechTypeWithBaseName:(NSString*) baseName
                                    greenTime:(NSTimeInterval) greenTime
                                   yellowTime:(NSTimeInterval) yellowTime
                                      redTime:(NSTimeInterval) redTime
                                    blinkTime:(NSTimeInterval) blinkTime
                                     stopTime:(NSTimeInterval) stopTime
{
    BSSpeechType* speechType = [BSSpeechType insertInManagedObjectContext:self.dataController.managedObjectContext];
    speechType.speechTypeName = [NSString stringWithFormat:@"%@ test run (%@)", baseName, self.testRunIdentifier];
    speechType.timeMarkGreen = @(greenTime);
    speechType.timeMarkYellow = @(yellowTime);
    speechType.timeMarkRed = @(redTime);
    speechType.timeMarkBlink = @(blinkTime);
    speechType.timeMarkStop = @(stopTime);
    return speechType;
}

#pragma mark - Tests


-(void) testStandardSpeech
{
    const NSTimeInterval greenTime = 3;
    const NSTimeInterval yellowTime = 7;
    const NSTimeInterval redTime = 11;
    const NSTimeInterval blinkTime = 13;
    const NSTimeInterval stopTime = 17;
    const NSTimeInterval speechTime = greenTime + 1;
    
    // TODO: 
    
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

@end
