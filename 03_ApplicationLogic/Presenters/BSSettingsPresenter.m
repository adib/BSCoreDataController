//
//  BSSettingsPresenter.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 10/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <StoreKit/StoreKit.h>

#if TARGET_OS_IPHONE
#import <UIKit/UIKit.h>
#endif

#import "SpeechTimerConstants.h"
#import "BSPangaturKeluwihan.h"

#import "BSSettingsPresenter.h"
#import "BSSettingsLogic.h"


@interface BSSettingsPresenter()

@property (nonatomic, strong, readonly) id<BSSettingsLogicAnalytics> analytics;

@end

@implementation BSSettingsPresenter

-(instancetype)initWithAnalytics:(id<BSSettingsLogicAnalytics>)analytics
{
    if(self = [super init]) {
        _analytics = analytics;
    }
    return self;
}

// MARK: - View Model

-(BOOL) statusTimeMarkAlertEnabled
{
    NSUserDefaults* userDefaults = [NSUserDefaults standardUserDefaults];
    return [userDefaults boolForKey:BSSpeechTimerPrefKeyTimeMarkAlert];
}

-(BOOL) statusLiftToFlagEnabled
{
    NSUserDefaults* userDefaults = [NSUserDefaults standardUserDefaults];
    return [userDefaults boolForKey:BSSpeechTimerPrefKeyAlertLiftToFlag];
}


// MARK: - Commands

-(void) commandRestoreTransactions
{
#ifndef BETA_VERSION
    [[SKPaymentQueue defaultQueue] restoreCompletedTransactions];
#endif
}

-(void) commandShowTips
{
    [self.analytics recordDisplayTips];
#if TARGET_OS_IPHONE
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:BSAppTipsURLString()]];
#endif

}

-(void) commandShowAppStore
{
    [self.analytics recordDisplayMobileStore];
#if TARGET_OS_IPHONE
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:BSMobileStoreURLString()]];
#endif
}

-(void) commandUpdateTimeMarkAlertEnabled:(BOOL) enabled;
{
    NSUserDefaults* userDefaults = [NSUserDefaults standardUserDefaults];
    [userDefaults setBool:enabled  forKey:BSSpeechTimerPrefKeyTimeMarkAlert];
}

-(void) commandUpdateLiftToFlagEnabled:(BOOL) enabled;
{
    NSUserDefaults* userDefaults = [NSUserDefaults standardUserDefaults];
    [userDefaults setBool:enabled  forKey:BSSpeechTimerPrefKeyAlertLiftToFlag];
}


@end
