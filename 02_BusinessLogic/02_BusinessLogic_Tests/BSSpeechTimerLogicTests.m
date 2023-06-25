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

#import "SpeechTimerConstants.h"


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


/**
 Tests a speech run in which the user pressed the start button once and then the stop button once for a qualifying (green flag) speech.
 */
-(void) testSimpleQualifyingSpeech
{
    const NSTimeInterval greenTime = 3;
    const NSTimeInterval yellowTime = 7;
    const NSTimeInterval redTime = 11;
    const NSTimeInterval blinkTime = 13;
    const NSTimeInterval stopTime = 17;
    const NSTimeInterval speechTime = greenTime + 1;
    
    // Data Setup
    [self.userDefaults setBool:YES forKey:BSSpeechTimerPrefKeyTimeMarkAlert];
    BSSpeechType* speechType = [self
        createSpeechTypeWithBaseName:@"Standard Speech"
                                greenTime:greenTime
                                yellowTime:yellowTime
                                redTime:redTime
                                blinkTime:blinkTime
                                stopTime:stopTime
    ];

    NSRunLoop* runLoop = [NSRunLoop mainRunLoop];

    [self.speechTimerLogic setSpeechType:speechType];
    XCTAssertEqual(self.speechTimerLogic.greenButtonState, BSSpeechTimerControlButtonStateStart, @"Button should be in a ready-to-start state");
    [self.speechTimerLogic greenButtonPressed:self];
    NSDate* targetStopDate = [NSDate dateWithTimeIntervalSinceNow:speechTime];
    XCTAssertEqual(self.speechTimerLogic.greenButtonState, BSSpeechTimerControlButtonStatePause, @"Green button should be in a Pause state");
    XCTAssertEqual(self.speechTimerLogic.redButtonState, BSSpeechTimerControlButtonStateStop, @"Red button should be in a Stop state");
    [runLoop runUntilDate:targetStopDate];
    [self.speechTimerLogic redButtonPressed:self];
    XCTAssertEqual(self.speechTimerLogic.redButtonState, BSSpeechTimerControlButtonStateReset, @"Red button should be in a Reset state");
    XCTAssertEqualWithAccuracy(self.speechTimerLogic.displayedTime, speechTime, 0.5 , @"Incorrect displayed time");
    
    id<BSSpeechLogEntry> speechLog = self.speechTimerLogic.speechLog;
    XCTAssertNotNil(speechLog, @"Missing Speech Log");
    XCTAssertEqual([speechLog currentTimeMark], BSSpeechTimeMarkGreen, @"Should be qualifying time");
    
    // alert verification
    [verifyCount(self.speechTimerLogicAlerterMock, times(1)) playMarkGreenSound];
    [verifyCount(self.speechTimerLogicAlerterMock, times(0)) playMarkYellowSound];
    [verifyCount(self.speechTimerLogicAlerterMock, times(0)) playMarkRedSound];
    [verifyCount(self.speechTimerLogicAlerterMock, times(0)) playMarkBlinkSound];

}

/**
 Tests a speech run in which the user pressed the start button once and then the stop button once for a dis-qualifying (red flag) speech.
 */
-(void) testSimpleDisQualifyingSpeech
{
    const NSTimeInterval greenTime = 2;
    const NSTimeInterval yellowTime = 3;
    const NSTimeInterval redTime = 7;
    const NSTimeInterval blinkTime = 11;
    const NSTimeInterval stopTime = 13;
    const NSTimeInterval speechTime = redTime + 1;
    
    // Data Setup
    [self.userDefaults setBool:YES forKey:BSSpeechTimerPrefKeyTimeMarkAlert];
    BSSpeechType* speechType = [self
        createSpeechTypeWithBaseName:@"Standard Speech"
                                greenTime:greenTime
                                yellowTime:yellowTime
                                redTime:redTime
                                blinkTime:blinkTime
                                stopTime:stopTime
    ];

    NSRunLoop* runLoop = [NSRunLoop mainRunLoop];

    [self.speechTimerLogic setSpeechType:speechType];
    
    // Start Speech
    XCTAssertEqual(self.speechTimerLogic.greenButtonState, BSSpeechTimerControlButtonStateStart, @"Button should be in a ready-to-start state");
    [self.speechTimerLogic greenButtonPressed:self];
    NSDate* targetStopDate = [NSDate dateWithTimeIntervalSinceNow:speechTime];
    XCTAssertEqual(self.speechTimerLogic.greenButtonState, BSSpeechTimerControlButtonStatePause, @"Green button should be in a Pause state");
    XCTAssertEqual(self.speechTimerLogic.redButtonState, BSSpeechTimerControlButtonStateStop, @"Red button should be in a Stop state");
    [runLoop runUntilDate:targetStopDate];
    [self.speechTimerLogic redButtonPressed:self];
    XCTAssertEqual(self.speechTimerLogic.redButtonState, BSSpeechTimerControlButtonStateReset, @"Red button should be in a Reset state");
    XCTAssertEqualWithAccuracy(self.speechTimerLogic.displayedTime, speechTime, 0.5 , @"Incorrect displayed time");
    // End of speech
    
    id<BSSpeechLogEntry> speechLog = self.speechTimerLogic.speechLog;
    XCTAssertNotNil(speechLog, @"Missing Speech Log");
    XCTAssertEqual([speechLog currentTimeMark], BSSpeechTimeMarkRed, @"Should be dis-qualifying time");
    
    // alert verification
    [verifyCount(self.speechTimerLogicAlerterMock, times(1)) playMarkGreenSound];
    [verifyCount(self.speechTimerLogicAlerterMock, times(1)) playMarkYellowSound];
    [verifyCount(self.speechTimerLogicAlerterMock, times(1)) playMarkRedSound];
    [verifyCount(self.speechTimerLogicAlerterMock, times(0)) playMarkBlinkSound];
}


@end
