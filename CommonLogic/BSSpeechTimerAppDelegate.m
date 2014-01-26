//
//  BSSpeechTimerAppDelegate.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 20-01-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//

#import <Crashlytics/Crashlytics.h>

#import "BSSpeechTimerAppDelegate.h"
#import "FoundationAdditions.h"
#import "SpeechTimerConstants.h"
#import "BSFeatureManager_AppStore.h"

@interface BSSpeechTimerAppDelegate ()<BSAppDelegate>

@end

@implementation BSSpeechTimerAppDelegate

-(void)applicationWillFinishLaunching
{
    NSDictionary* userDefaults = [NSDictionary dictionaryWithContentsOfURL:[[NSBundle mainBundle] URLForResource:@"UserDefaults" withExtension:@"plist"]];
    [[NSUserDefaults standardUserDefaults] registerDefaults:userDefaults];

    // TODO: uncomment this once we got the App Store entry verified.
    [[BSFeatureManager defaultInstance] startupVerifyStart];
}


-(void) applicationDidFinishLaunching
{
    [Crashlytics startWithAPIKey:@"7d4879a85a7c0641f192d541cf263f0337c3b02c"];
}


#pragma mark NSObject

+(void)initialize
{
    if (self == [BSSpeechTimerAppDelegate class]) {
        BSFeatureManager* mgr =[BSFeatureManager_AppStore new];
        [BSFeatureManager setDefaultInstance:mgr];
        mgr.allOptionalFeatureIdentifiers = @[BSSpeechTimerInAppCustomSpeechTypesProductID];
    }
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}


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

-(IBAction) showAppFeedbackScreen:(id)sender
{
    NSDictionary* infoDictionary = [[NSBundle mainBundle] infoDictionary];
    NSString* appVersion = infoDictionary[@"CFBundleShortVersionString"];
    NSString* appBuild = infoDictionary[@"CFBundleVersion"];
    NSString* subject = [NSString stringWithFormat:NSLocalizedString(@"Feedback: %@ %@ (%@)",@"Feedback Subject"),[self appDisplayName],appVersion,appBuild];
    NSString* email = @"support@basil-salad.com";
    NSString* urlString = [NSString stringWithFormat:@"mailto:%@?Subject=%@",email,[subject stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding]];
    NSURL* mailURL = [NSURL URLWithString:urlString];
#if TARGET_OS_IPHONE
    [[UIApplication sharedApplication] openURL:mailURL];
#else
    [[NSWorkspace sharedWorkspace] openURL:mailURL];
#endif
}


@end
