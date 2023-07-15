//
//  BSNotificationSetupPresenter.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 17/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol BSUserPermissionSetupPresenterOutput;

NS_ASSUME_NONNULL_BEGIN

typedef enum {
    BSUserPermissionStatusUnknown,
    BSUserPermissionStatusRequesting,
    BSUserPermissionStatusGranted,
    BSUserPermissionStatusRejected
} BSUserPermissionStatus;


@interface BSUserPermissionSetupPresenter : NSObject


@property (nonatomic, weak) id<BSUserPermissionSetupPresenterOutput> output;

-(void) configureOutput;

-(void) commandEnableNotification;

-(void) commandEnableContactAccess;

-(void) commandOnboardingCompleted;

@property (nonatomic, readonly) NSString* dialogTitleLabel;

@property (nonatomic, readonly) NSString* contactPermissionHeadingLabel;

@property (nonatomic, readonly) NSString* contactPermissionDetailLabel;

@property (nonatomic, readonly) NSString* notificationPermissionHeadingLabel;

@property (nonatomic, readonly) NSString* notificationPermissionDetailLabel;


@property (nonatomic, readonly) BSUserPermissionStatus contactPermissionStatus;

@property (nonatomic, readonly) BSUserPermissionStatus notificationPermissionStatus;

@property (nonatomic, readonly) BOOL canDismissDialog;

@end


@protocol BSUserPermissionSetupPresenterOutput

-(void) setEnableNotificationButtonText:(NSString*) text enabled:(BOOL) enabled;

-(void) setNotificationInfoText:(NSString*) text;

- (void)setNavigationTitle:(nonnull NSString *)title;

-(void) dismiss;

-(void) didUpdateContactPermissionStatus;

-(void) didUpdateNotificationPermissionStatus;

-(void) didUpdateCanDismissDialog;

@end


NS_ASSUME_NONNULL_END
