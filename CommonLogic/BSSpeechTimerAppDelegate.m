//
//  BSSpeechTimerAppDelegate.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 20-01-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//
#import <UserNotifications/UserNotifications.h>

#import <CocoaLumberjack/CocoaLumberjack.h>

#import "BSSpeechTimerAppDelegate.h"
#import "FoundationAdditions.h"
#import "SpeechTimerConstants.h"
#import "BSPangaturKeluwihan.h"
#import "BSLineNumberLogFormatter.h"

#import "BSSpeechTimerUserNotificationHandler.h"

@interface BSSpeechTimerAppDelegate ()<BSAppDelegate>

@property (nonatomic, strong) BSSpeechTimerUserNotificationHandler* notificationHandler;

@end

@implementation BSSpeechTimerAppDelegate {
    DDFileLogger* _fileLogger;
}


-(void) openSystemBrowserAtURL:(NSURL*) url
{
#if TARGET_OS_IPHONE
    [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
#else
    // TODO: use NSWorkspaceOpenConfiguration to open the browser and activate it.
    [[NSWorkspace sharedWorkspace] openURL:url];
#endif

}
-(void) setupRetentionNotification
{
    const NSTimeInterval RETENTION_TIME = 14 * 24 * 60 * 60;
    NSString* const notificationRequestIdentifier = BSUserNotificationIdentifierRetentionMessage;
    
    // OS X local notifications rely on talking to a server process, so it's a good idea to put it in background.
    dispatch_queue_t setupQueue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_LOW, 0);
    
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


    NSProcessInfo* processInfo = [NSProcessInfo processInfo];
    id<NSObject> notificationRequestActivity = [processInfo beginActivityWithOptions:NSActivityBackground reason:[NSString stringWithFormat:@"Scheduling retention notification"]];
    dispatch_async(setupQueue, ^{
        if (@available(iOS 10.0, macOS 10.14, *)) {
            UNMutableNotificationContent* notificationContent = [UNMutableNotificationContent new];
            notificationContent.title = BSSpeechTimerFullAppName();
            notificationContent.body = retentionMessage();
            if(@available(ios 15.0, macos 12.0, tvOS 15.0, watchOS 8.0, *)) {
                notificationContent.interruptionLevel = UNNotificationInterruptionLevelPassive;
            }
            
            UNTimeIntervalNotificationTrigger* notificationTrigger = [UNTimeIntervalNotificationTrigger triggerWithTimeInterval:RETENTION_TIME repeats:NO];
            
            UNNotificationRequest* notificationRequest = [UNNotificationRequest requestWithIdentifier:notificationRequestIdentifier content:notificationContent trigger:notificationTrigger];
            
            
            UNUserNotificationCenter* notificationCenter = [UNUserNotificationCenter currentNotificationCenter];
            [notificationCenter addNotificationRequest:notificationRequest withCompletionHandler:^(NSError * _Nullable notificationError) {
                if (notificationError) {
                    DDLogError(@"Could not schedule retention notification  - error: %@", notificationError);
                }
                [processInfo endActivity:notificationRequestActivity];
            }];
        } else {
#if !TARGET_OS_IPHONE
            // macOS 10.13
            NSUserNotificationCenter* userNotificationCenter = [NSUserNotificationCenter defaultUserNotificationCenter];
            NSArray* scheduledNotifications = userNotificationCenter.scheduledNotifications;
            NSMutableArray* localNotifications = [NSMutableArray arrayWithCapacity:scheduledNotifications.count * 2];
            [localNotifications addObjectsFromArray:scheduledNotifications];
            [localNotifications addObjectsFromArray:userNotificationCenter.deliveredNotifications];
            
            NSMutableArray* localNotificationsToRemove = [NSMutableArray arrayWithCapacity:localNotifications.count];
            for (id notification in localNotifications) {
                NSDictionary* userInfo = [notification userInfo];
                NSString* messageIdentifier = userInfo[BSSpeechTimerRetentionMessageKey];
                if (messageIdentifier && [notificationRequestIdentifier isEqual:messageIdentifier]) {
                    [localNotificationsToRemove addObject:notification];
                }
            }
            
            for (NSUserNotification* notificationToRemove in localNotificationsToRemove) {
                if (notificationToRemove.presented || (notificationToRemove.actualDeliveryDate && [notificationToRemove.actualDeliveryDate timeIntervalSinceNow] <= 0) ) {
                    [userNotificationCenter removeDeliveredNotification:notificationToRemove];
                } else {
                    [userNotificationCenter removeScheduledNotification:notificationToRemove];
                }
            }
            
            NSUserNotification* retentionNotification = [NSUserNotification new];
            retentionNotification.title = retentionMessage();
            retentionNotification.deliveryDate = [NSDate dateWithTimeIntervalSinceNow:RETENTION_TIME];
            retentionNotification.userInfo = @{
                BSSpeechTimerRetentionMessageKey : notificationRequestIdentifier
            };
            
            [userNotificationCenter scheduleNotification:retentionNotification];
#endif
            [processInfo endActivity:notificationRequestActivity];
        }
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
    
    if (@available(macOS 10.14, *)) {
        self.notificationHandler = [BSSpeechTimerUserNotificationHandler new];
        [UNUserNotificationCenter currentNotificationCenter].delegate = self.notificationHandler;
    }

    BSFMStartupVerify(@[BSSpeechTimerInAppCustomSpeechTypesProductID, BSSpeechTimerInAppCustomSpeechTypesPromotionProductID]);
    
    [self setupRetentionNotification];
}


-(void) applicationDidFinishLaunching
{
    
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
    [self openSystemBrowserAtURL:appStoreURL];
}


-(IBAction) showAppFeedbackScreen:(id)sender
{
    NSString* appDisplayName = BSGetAppDisplayName();
    NSDictionary* infoDictionary = [[NSBundle mainBundle] infoDictionary];
    NSString* appVersion = infoDictionary[@"CFBundleShortVersionString"];
    NSString* appBuild = infoDictionary[@"CFBundleVersion"];
    NSString* subject = [NSString stringWithFormat:NSLocalizedString(@"Feedback: %@ %@ (%@)",@"Feedback Subject"),appDisplayName, appVersion,appBuild];
    NSString* defaultRecipient = @"support@basil-salad.com";
    
    NSMutableCharacterSet* urlArgumentAllowedCharacterSet = [[NSCharacterSet URLFragmentAllowedCharacterSet] mutableCopy];
    [urlArgumentAllowedCharacterSet removeCharactersInString:@"=?&"];

    
#if TARGET_OS_IPHONE
    NSString* mailURLString = [NSString stringWithFormat:@"mailto:%@?Subject=%@",defaultRecipient,[subject stringByAddingPercentEncodingWithAllowedCharacters:urlArgumentAllowedCharacterSet]];
    [self openSystemBrowserAtURL:[NSURL URLWithString:mailURLString]];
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
        NSString* subjectArgument = [subject stringByAddingPercentEncodingWithAllowedCharacters:urlArgumentAllowedCharacterSet];
        NSString* urlString = [NSString stringWithFormat:@"mailto:%@?Subject=%@",defaultRecipient,subjectArgument];

        NSURL* mailURL = [NSURL URLWithString:urlString];
        [[NSWorkspace sharedWorkspace] openURL:mailURL];
    }
#endif
}


@end
