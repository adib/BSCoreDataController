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

-(void) setupRetentionNotification
{
    const NSTimeInterval RETENTION_TIME = 14 * 24 * 60 * 60;
#if TARGET_OS_IPHONE
    dispatch_queue_t setupQueue = dispatch_get_main_queue();
#else
    // OS X local notifications rely on talking to a server process, so it's a good idea to put it in background.
    dispatch_queue_t setupQueue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_LOW, 0);
#endif
    
    dispatch_async(setupQueue, ^{
#if TARGET_OS_IPHONE
        UIApplication* application = [UIApplication sharedApplication];
        NSArray* localNotifications = application.scheduledLocalNotifications;
#else
        NSUserNotificationCenter* userNotificationCenter = [NSUserNotificationCenter defaultUserNotificationCenter];
        NSArray* scheduledNotifications = userNotificationCenter.scheduledNotifications;
        NSMutableArray* localNotifications = [NSMutableArray arrayWithCapacity:scheduledNotifications.count * 2];
        [localNotifications addObjectsFromArray:scheduledNotifications];
        [localNotifications addObjectsFromArray:userNotificationCenter.deliveredNotifications];
#endif
        NSMutableArray* localNotificationsToRemove = [NSMutableArray arrayWithCapacity:localNotifications.count];
        for (id notification in localNotifications) {
            NSDictionary* userInfo = [notification userInfo];
            if ([userInfo[BSSpeechTimerRetentionMessageKey] boolValue]) {
                [localNotificationsToRemove addObject:notification];
            }
        }
        
#if TARGET_OS_IPHONE
        for (UILocalNotification* notificationToRemove in localNotificationsToRemove) {
            [application cancelLocalNotification:notificationToRemove];
        }
#else
        for (NSUserNotification* notificationToRemove in localNotificationsToRemove) {
            if (notificationToRemove.presented || (notificationToRemove.actualDeliveryDate && [notificationToRemove.actualDeliveryDate timeIntervalSinceNow] <= 0) ) {
                [userNotificationCenter removeDeliveredNotification:notificationToRemove];
            } else {
                [userNotificationCenter removeScheduledNotification:notificationToRemove];
            }
        }
#endif
        
        NSString* (^retentionMessage)() = ^() {
            NSArray* messages = @[
                             NSLocalizedString(@"Have you been practicing your speeches lately?", @"Retention Message"),
                             NSLocalizedString(@"How's your speech club doing?", @"Retention message"),
                             NSLocalizedString(@"Why don't you be a grammarian & timekeeper in the next meetup?", @"Retention message")
                             ];
            NSUInteger messagesCount = messages.count;
            NSUInteger messagesIndex = random() % messagesCount;
            return messages[messagesIndex];
        };
        
        
#if TARGET_OS_IPHONE
        UILocalNotification* retentionNotification = [UILocalNotification new];
        retentionNotification.alertBody = retentionMessage();
        retentionNotification.fireDate = [NSDate dateWithTimeIntervalSinceNow:RETENTION_TIME];
#else
        NSUserNotification* retentionNotification = [NSUserNotification new];
        retentionNotification.title = retentionMessage();
        retentionNotification.deliveryDate = [NSDate dateWithTimeIntervalSinceNow:RETENTION_TIME];
#endif // TARGET_OS_IPHONE
        
        retentionNotification.userInfo = @{ BSSpeechTimerRetentionMessageKey: @(YES)};

#if TARGET_OS_IPHONE
        [application scheduleLocalNotification:retentionNotification];
#else
        [userNotificationCenter scheduleNotification:retentionNotification];
#endif // TARGET_OS_IPHONE
    });
}

-(void)applicationWillFinishLaunching
{
    srandomdev();
    NSDictionary* userDefaults = [NSDictionary dictionaryWithContentsOfURL:[[NSBundle mainBundle] URLForResource:@"UserDefaults" withExtension:@"plist"]];
    [[NSUserDefaults standardUserDefaults] registerDefaults:userDefaults];

    // TODO: uncomment this once we got the App Store entry verified.
    [[BSFeatureManager defaultInstance] startupVerifyStart];
    [self setupRetentionNotification];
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
