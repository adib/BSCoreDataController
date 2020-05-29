//
//  BSNotificationSetupPresenter.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 17/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol BSNotificationSetupPresenterOutput;

NS_ASSUME_NONNULL_BEGIN

@interface BSNotificationSetupPresenter : NSObject


@property (nonatomic, weak) id<BSNotificationSetupPresenterOutput> output;

-(void) configureOutput;

-(void) commandEnableNotification;

-(void) commandOnboardingCompleted;


@end


@protocol BSNotificationSetupPresenterOutput

-(void) setEnableNotificationButtonText:(NSString*) text enabled:(BOOL) enabled;

-(void) setNotificationInfoText:(NSString*) text;

- (void)setNavigationTitle:(nonnull NSString *)title;

-(void) dismiss;

@end


NS_ASSUME_NONNULL_END
