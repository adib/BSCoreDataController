//
//  BSSpeechTimerAppDelegate.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 20-01-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//

#import <Crashlytics/Crashlytics.h>
#import <DDFileLogger.h>
#import <DDTTYLogger.h>

#import "BSSpeechTimerAppDelegate.h"
#import "FoundationAdditions.h"
#import "SpeechTimerConstants.h"
#import "BSPangaturKeluwihan.h"
#import "BSLineNumberLogFormatter.h"
#import "BSCrashLyticsLogger.h"

@interface BSSpeechTimerAppDelegate ()<BSAppDelegate>

@end

@implementation BSSpeechTimerAppDelegate {
    DDFileLogger* _fileLogger;
}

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
        
        NSString* (^retentionMessage)(void) = ^() {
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
    
    DDFileLogger* fileLogger = [[DDFileLogger alloc] init];
    fileLogger.rollingFrequency = 60 * 60 * 24; // 24 hour rolling
    fileLogger.logFileManager.maximumNumberOfLogFiles = 7;
    [fileLogger setLogFormatter:[BSLineNumberLogFormatter new]];
    [DDLog addLogger:fileLogger];
    _fileLogger = fileLogger;
    
#ifndef NDEBUG
    DDTTYLogger* ttyLogger = [DDTTYLogger sharedInstance];
    [ttyLogger setLogFormatter:[BSLineNumberLogFormatter new]];
    [DDLog addLogger:ttyLogger];
#endif

    NSDictionary* userDefaults = [NSDictionary dictionaryWithContentsOfURL:[[NSBundle mainBundle] URLForResource:@"UserDefaults" withExtension:@"plist"]];
    [[NSUserDefaults standardUserDefaults] registerDefaults:userDefaults];

    BSFMStartupVerify(@[BSSpeechTimerInAppCustomSpeechTypesProductID]);
    
    [self setupRetentionNotification];
}


-(void) applicationDidFinishLaunching
{
    [Crashlytics startWithAPIKey:@"7d4879a85a7c0641f192d541cf263f0337c3b02c"];
    
    BSCrashLyticsLogger* clsLogger = [BSCrashLyticsLogger new];
    [clsLogger setLogFormatter:[BSLineNumberLogFormatter new]];
    [DDLog addLogger:clsLogger];
}


#pragma mark NSObject

+(void)initialize
{
    if (self == [BSSpeechTimerAppDelegate class]) {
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
    NSString* defaultRecipient = @"support@basil-salad.com";
    
#if TARGET_OS_IPHONE
    NSString* mailURLString = [NSString stringWithFormat:@"mailto:%@?Subject=%@",defaultRecipient,[subject stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet alphanumericCharacterSet]]];
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:mailURLString]];
#else
    BOOL archiveTaskLaunched = NO;
    if ([NSSharingService instancesRespondToSelector:@selector(recipients)]) {
        // 10.9 only, allows to specify recipients
        NSString* logsDirectory = [_fileLogger.logFileManager logsDirectory];
        DDLogDebug(@"Sharing on 10.9");
        if(logsDirectory) {
            NSFileManager* fileManager = [NSFileManager defaultManager];
            NSString* tempDir = [NSTemporaryDirectory() stringByAppendingPathComponent:[[NSUUID UUID] UUIDString]];
            [fileManager createDirectoryAtPath:tempDir withIntermediateDirectories:YES attributes:nil error:nil];
            NSString* logArchiveFile = [tempDir stringByAppendingPathComponent:@"logs.tar.bz2"];
            NSTask* task = [NSTask new];
            task.launchPath = @"/usr/bin/tar";
            task.currentDirectoryPath = logsDirectory;
            task.arguments = @[@"-cjf",logArchiveFile,@"."];
            NSArray* programArguments = nil;
            @try {
                [task launch];
                archiveTaskLaunched = YES;
            }
            @catch (NSException * e) {
                DDLogError(@"Failed launching %@ arguments: %@ exception is: %@ ",task.launchPath,programArguments,e);
            }
            @finally {
                // nothing yet
            }
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_LOW, 0), ^{
                NSBundle* bundle = [NSBundle mainBundle];
                NSURL* templateResource = [bundle URLForResource:@"feedback-template" withExtension:@"txt"];
                NSString* mailBody = [NSString stringWithContentsOfURL:templateResource encoding:NSUTF8StringEncoding error:nil];
                
                [task waitUntilExit];
                dispatch_async(dispatch_get_main_queue(), ^{
                    NSSharingService* mailShare = [NSSharingService sharingServiceNamed:NSSharingServiceNameComposeEmail];
                    mailShare.subject = subject;
                    mailShare.recipients = @[defaultRecipient];
                    [mailShare performWithItems:@[mailBody,[NSURL fileURLWithPath:logArchiveFile]]];
                });
            });
        }
    }
    
    // if 'tar' failed to launch or not on 10.9
    if (!archiveTaskLaunched) {
        NSString* urlString = [NSString stringWithFormat:@"mailto:%@?Subject=%@",defaultRecipient,[subject stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding]];
        NSURL* mailURL = [NSURL URLWithString:urlString];
        [[NSWorkspace sharedWorkspace] openURL:mailURL];
    }
#endif
}


@end
