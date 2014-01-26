//
//  BSSpeechTimerAppDelegate.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 20-01-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//

#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#else
#import <Foundation/Foundation.h>
#endif


@interface BSSpeechTimerAppDelegate :
#if TARGET_OS_IPHONE
UIResponder
#else
NSObject
#endif

-(NSString *)appDisplayName;

-(NSString*) appProductURLString;

-(IBAction) showAppPurchaseScreen:(id)sender;
-(IBAction) showAppFeedbackScreen:(id)sender;

-(void) applicationWillFinishLaunching;
-(void) applicationDidFinishLaunching;

@end
