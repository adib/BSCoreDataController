//
//  BSNotificationSetupPresenter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 17/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#else
#import <AppKit/AppKit.h>
#endif

#import <UserNotifications/UserNotifications.h>
#import <Contacts/Contacts.h>

#import "BSUserPermissionSetupPresenter.h"
#import "SpeechTimerConstants.h"

@interface BSUserPermissionSetupPresenter ()



@property (nonatomic, readwrite) BSUserPermissionStatus contactPermissionStatus;

@property (nonatomic, readwrite) BSUserPermissionStatus notificationPermissionStatus;

@end


@implementation BSUserPermissionSetupPresenter


-(void)configureOutput
{
    [self.output setNotificationInfoText:NSLocalizedString(@"Please enable notifications so that Speech Timer can notify you when it is time to alert the speaker when the application is running in the background.", @"Notification Info Label")];
    [self.output setNavigationTitle:NSLocalizedString(@"Notification Setup", @"Onboarding notification setup - navigation title")];
    [self updateNotificationEnabled:NO];
}

-(void) updateNotificationEnabled:(BOOL) enabled
{
    if (enabled) {
        [self.output setEnableNotificationButtonText:NSLocalizedString(@"Notifications Enabled",@"Enable Notification Button") enabled:NO];
    } else {
        [self.output setEnableNotificationButtonText:NSLocalizedString(@"Enable Notifications", @"Enable Notification Button") enabled:YES];
    }
}


// MARK: - Title Labels

-(NSString*) dialogTitleLabel
{
    return NSLocalizedString(@"Grant Permissions", @"User Permission Dialog - title label");
}

-(NSString*) contactPermissionHeadingLabel
{
    return NSLocalizedString(@"Contacts", @"User Permission Dialog - Contacts access permission title label");
}

-(NSString*) contactPermissionDetailLabel
{
    return NSLocalizedString(@"Auto-complete orator names and e-mail addresses from your contacts", @"User Permission Dialog - Contacts access permission detail label");
}

-(NSString*) notificationPermissionHeadingLabel
{
    return NSLocalizedString(@"Notification", @"User Permission Dialog - Notifications access permission title label");
}

-(NSString*) notificationPermissionDetailLabel
{
    return NSLocalizedString(@"Notifies you when it is time to alert the speaker.", @"User Permission Dialog - Notifications access permission detail label");
}

// MARK: - Status

-(void)setNotificationPermissionStatus:(BSUserPermissionStatus)notificationPermissionStatus
{
    if(notificationPermissionStatus != _notificationPermissionStatus) {
        _notificationPermissionStatus = notificationPermissionStatus;
        [self.output didUpdateNotificationPermissionStatus];
    }
}

-(void)setContactPermissionStatus:(BSUserPermissionStatus)contactPermissionStatus
{
    if(contactPermissionStatus != _contactPermissionStatus) {
        _contactPermissionStatus = contactPermissionStatus;
        [self.output didUpdateContactPermissionStatus];
    }
}

// MARK: - Command Handlers


-(void) commandEnableNotification;
{
    if (@available(iOS 10.0, macOS 10.14, *)) {
        self.notificationPermissionStatus = BSUserPermissionStatusRequesting;
        [[UNUserNotificationCenter currentNotificationCenter] requestAuthorizationWithOptions:UNAuthorizationOptionSound | UNAlertStyleBanner completionHandler:^(BOOL granted, NSError * _Nullable error) {
            DDLogDebug(@"Authorization granted: %d error: %@", granted,error);
            dispatch_async(dispatch_get_main_queue(), ^{
                self.notificationPermissionStatus
                    = granted ?
                    BSUserPermissionStatusGranted :
                    BSUserPermissionStatusRejected;
            });
        }];
    } else {
        // TODO: raise dialog for no notification support?
        self.notificationPermissionStatus = BSUserPermissionStatusRejected;
    }
}


-(void) commandEnableContactAccess
{
    self.contactPermissionStatus = BSUserPermissionStatusRequesting;
    CNContactStore* contactStore = [CNContactStore new];
    [contactStore requestAccessForEntityType:CNEntityTypeContacts completionHandler:^(BOOL granted, NSError * _Nullable error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            self.contactPermissionStatus = granted ? BSUserPermissionStatusGranted : BSUserPermissionStatusRejected;
        });
    }];
}

-(void) commandOnboardingCompleted;
{
    NSUserDefaults* defaults = [NSUserDefaults standardUserDefaults];
    [defaults setBool:YES forKey:BSSpeechTimerPrefKeyOnboardingCompleted];
    [self.output dismiss];
}

@end
