//
//  UnitTestFactories.m
//  CommonLogicTests
//
//  Created by Sasmito Adibowo on 17/6/23.
//  Copyright © 2023 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <XCTest/XCTest.h>

#import "UnitTestFactories.h"

#import "BSSpeechTimerDataController.h"


BSSpeechTimerDataController* BSCreateTestSpeechTimerDataController(XCTestCase* testCase, NSUUID* testRunIdentifier)
{
    NSFileManager* fm = [NSFileManager defaultManager];

    NSString* tempDir = NSTemporaryDirectory();
    NSURL* tempURL = [NSURL fileURLWithPath:tempDir];
    NSString* dirName = [NSString stringWithFormat:@"test_BSSpeechTimerDataController_%@",[testRunIdentifier UUIDString]];
    NSURL* dataDir = [tempURL URLByAppendingPathComponent:dirName];
    NSError* dirCreateError = nil;
    [fm createDirectoryAtURL:dataDir withIntermediateDirectories:YES attributes:nil error:&dirCreateError];
    XCTAssertNil(dirCreateError);
    NSURL* filePackageURL = [dataDir URLByAppendingPathComponent:@"Test.data"];
    BSSpeechTimerDataController* dataCtrl = [[BSSpeechTimerDataController alloc] initWithFilePackageURL:filePackageURL];
    XCTestExpectation* openCompleted = [testCase expectationWithDescription:@"Data file open completed"];
    
    [dataCtrl openWithCompletionHandler:^(BOOL success) {
        XCTAssertTrue(success);
        [openCompleted fulfill];
    }];
    [testCase waitForExpectations:@[openCompleted] timeout:3];
    [testCase addTeardownBlock:^{
        [dataCtrl closeWithCompletionHandler:^(BOOL success) {
            if(!success) {
                XCTFail(@"Failed to close test data controller");
            }
        }];
    }];
    return dataCtrl;
}


NSUserDefaults* BSCreateTestUserDefaults(XCTestCase* testCase, NSUUID* testRunIdentifier)
{
    NSString* userDefaultsDomain = [NSString stringWithFormat:@"test_%@",testRunIdentifier];
    NSUserDefaults* userDefaults =  [[NSUserDefaults alloc] initWithSuiteName:userDefaultsDomain];
    [userDefaults removeVolatileDomainForName:userDefaultsDomain];
    [testCase addTeardownBlock:^{
        [userDefaults removePersistentDomainForName:userDefaultsDomain];
    }];
    return userDefaults;
}

