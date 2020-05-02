//
//  BSSpeechTimerMainScreenWireframe.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 23/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <UIKit/UIKit.h>

@class BSSpeechTimerDataController;


NS_ASSUME_NONNULL_BEGIN

@interface BSSpeechTimerMainScreenWireframe : NSObject


-(instancetype) initWithSessionIdentifier:(NSString*) sessionIdentifier dataController:(BSSpeechTimerDataController*) ctrl;

-(UIViewController*) newInitialViewControllerWithStateRestorationActivity:(NSUserActivity* _Nullable) activity;

@property(nonatomic,readonly) NSString* sessionIdentifier;

// `userActivity` must contain all view state that the user sees - including modal dialogs

@property (nonatomic, strong) NSUserActivity* userActivity;

-(void) didBecomeActive;
-(void) willResignActive;

-(void) didEnterBackground;
-(void) willEnterForeground;

+(NSString*) activityType;


@end

extern NSString* const BSSpeechTimerViewControllerRestorationIdentifier;
extern NSString* const BSSpeechHistoryListViewControllerRestorationIdentifier;
extern NSString* const BSSpeechConfigViewControllerRestorationIdentifier;
extern NSString* const BSSettingsViewControllerRestorationIdentifier;

extern NSString* const BSSpeechHistoryNavigationControllerRestorationIdentifier;
extern NSString* const BSSpeechConfigNavigationControllerRestorationIdentifier;
extern NSString* const BSSettingsNavigationControllerRestorationIdentifier;

extern NSString* const BSMainTabBarController;

extern NSString* const BSSpeechTypeSelectionNavigationControllerRestorationID;

NS_ASSUME_NONNULL_END
