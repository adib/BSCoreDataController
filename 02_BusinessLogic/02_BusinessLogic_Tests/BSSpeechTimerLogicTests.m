//
//  BSSpeechTimerLogicTests.m
//  CommonLogicTests
//
//  Created by Sasmito Adibowo on 17/6/23.
//  Copyright © 2023 Basil Salad Software. All rights reserved.
//

#import <XCTest/XCTest.h>

#import "UnitTestFactories.h"

#import "BSSpeechTimerDataController.h"

@interface BSSpeechTimerLogicTests : XCTestCase

@property (nonatomic, readonly) NSUserDefaults* userDefaults;

@property (nonatomic, readonly) NSUUID* testRunIdentifier;

@property (nonatomic, readonly) BSSpeechTimerDataController* dataController;

@end

@implementation BSSpeechTimerLogicTests


- (void)setUp
{
    // Put setup code here. This method is called before the invocation of each test method in the class.
    _testRunIdentifier = [NSUUID new];
    _userDefaults = BSCreateTestUserDefaults(self, self.testRunIdentifier);
    _dataController = BSCreateTestSpeechTimerDataController(self, self.testRunIdentifier);
}

- (void)tearDown {
    // Put teardown code here. This method is called after the invocation of each test method in the class.
    _userDefaults = nil;
    _dataController = nil;
    _testRunIdentifier = nil;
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
