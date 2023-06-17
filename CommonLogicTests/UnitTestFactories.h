//
//  UnitTestFactories.h
//  CommonLogicTests
//
//  Created by Sasmito Adibowo on 17/6/23.
//  Copyright © 2023 Basil Salad Software. All rights reserved.
//

#ifndef UnitTestFactories_h
#define UnitTestFactories_h

@class NSUUID;
@class NSUserDefaults;

@class XCTestCase;

@class BSSpeechTimerDataController;




BSSpeechTimerDataController* BSCreateTestSpeechTimerDataController(XCTestCase* testCase, NSUUID* testRunIdentifier);

NSUserDefaults* BSCreateTestUserDefaults(XCTestCase* testCase, NSUUID* testRunIdentifier);

#endif /* UnitTestFactories_h */
