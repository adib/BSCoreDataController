//
//  BSSpeechTimerAppDelegate.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 20-01-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//

#import "BSSpeechTimerAppDelegate.h"
#import "FoundationAdditions.h"
#import "SpeechTimerConstants.h"

@interface BSSpeechTimerAppDelegate ()<BSAppDelegate>

@end

@implementation BSSpeechTimerAppDelegate

#pragma mark BSAppDelegate

-(NSString *)appDisplayName
{
    return @"Speech Timer";
}

-(NSString*) appProductURLString
{
#if TARGET_OS_IPHONE
    return @"http://basilsalad.com/ios/speech-timer/";
#else
    return @"http://basilsalad.com/os-x/speech-timer/";
#endif
}

-(IBAction) showAppPurchaseScreen:(id)sender
{
    NSURL* appStoreURL = [NSURL URLWithString:BSAppStoreURLString];
#if TARGET_OS_IPHONE
    [[UIApplication sharedApplication] openURL:appStoreURL];
#else
    [[NSWorkspace sharedWorkspace] openURL:appStoreURL];
#endif
}

@end
