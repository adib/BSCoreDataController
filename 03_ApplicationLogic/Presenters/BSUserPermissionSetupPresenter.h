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

@interface BSUserPermissionSetupPresenter : NSObject


@property (nonatomic, weak) id<BSUserPermissionSetupPresenterOutput> output;

-(void) configureOutput;

-(void) commandEnableNotification;

-(void) commandOnboardingCompleted;


@end


@protocol BSUserPermissionSetupPresenterOutput

-(void) setEnableNotificationButtonText:(NSString*) text enabled:(BOOL) enabled;

-(void) setNotificationInfoText:(NSString*) text;

- (void)setNavigationTitle:(nonnull NSString *)title;

-(void) dismiss;

@end


NS_ASSUME_NONNULL_END
