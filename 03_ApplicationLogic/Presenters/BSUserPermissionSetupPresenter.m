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

@property (nonatomic, readwrite) BOOL canDismissDialog;

@end


@implementation BSUserPermissionSetupPresenter


-(void)configureOutput
{
    [self.output userPermissionSetupPresenterDidUpdateNavigationTitle:self];
}


-(void) updateCanDismissDialog
{
    BOOL (^isTerminalStatus)(BSUserPermissionStatus) =  ^(BSUserPermissionStatus status) {
        return (BOOL) (status == BSUserPermissionStatusGranted || status == BSUserPermissionStatusRejected);
    };
    BOOL newCanDismissDialog
        =  isTerminalStatus(self.contactPermissionStatus)
        && isTerminalStatus(self.notificationPermissionStatus);
    if(self.canDismissDialog != newCanDismissDialog) {
        self.canDismissDialog = newCanDismissDialog;
        [self.output userPermissionSetupPresenterDidUpdateCanDismissDialog:self];
    }
}

// MARK: - Title Labels

-(NSString*) navigationTitle
{
    return NSLocalizedString(@"Grant Permissions", @"User Permission Dialog - navigation title");
}

-(NSString*) dialogTitleLabel
{
    return NSLocalizedString(@"Grant Permissions", @"User Permission Dialog - title label");
}

-(NSString*) contactPermissionHeadingLabel
{
    return NSLocalizedString(@"Contacts Access", @"User Permission Dialog - Contacts access permission title label");
}

-(NSString*) contactPermissionDetailLabel
{
    return NSLocalizedString(@"Allow Speech Timer to auto-complete speaker names and e-mail addresses from your contacts.", @"User Permission Dialog - Contacts access permission detail label");
}

-(NSString*) notificationPermissionHeadingLabel
{
    return NSLocalizedString(@"Notifications Access", @"User Permission Dialog - Notifications access permission title label");
}

-(NSString*) notificationPermissionDetailLabel
{
    return NSLocalizedString(@"Allow Speech Timer to notify you to alert the speaker.", @"User Permission Dialog - Notifications access permission detail label");
}

// MARK: - Status

-(void)setNotificationPermissionStatus:(BSUserPermissionStatus)notificationPermissionStatus
{
    if(notificationPermissionStatus != _notificationPermissionStatus) {
        _notificationPermissionStatus = notificationPermissionStatus;
        [self.output userPermissionSetupPresenterDidUpdateNotificationPermissionStatus:self];
        [self updateCanDismissDialog];
    }
}

-(void)setContactPermissionStatus:(BSUserPermissionStatus)contactPermissionStatus
{
    if(contactPermissionStatus != _contactPermissionStatus) {
        _contactPermissionStatus = contactPermissionStatus;
        [self.output userPermissionSetupPresenterDidUpdateContactPermissionStatus:self];
        [self updateCanDismissDialog];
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
    [self.output userPermissionSetupPresenterRequestDismiss:self];
}

@end
