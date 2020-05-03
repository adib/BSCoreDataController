//
//  BSSpeechTimerMainScreenWireframe.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 23/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <UIKit/UIKit.h>

@class BSSpeechTimerDataController;
@protocol BSSpeechTimerMainScreenWireframeDelegate;


NS_ASSUME_NONNULL_BEGIN

@interface BSSpeechTimerMainScreenWireframe : NSObject


-(instancetype) initWithDataController:(BSSpeechTimerDataController*) ctrl;

-(UIViewController*) newInitialViewControllerWithStateRestorationActivity:(NSUserActivity* _Nullable) activity;

@property (nonatomic, weak) id<BSSpeechTimerMainScreenWireframeDelegate> delegate;

// `userActivity` must contain all view state that the user sees - including modal dialogs

@property (nonatomic, strong) NSUserActivity* userActivity;

-(void) didBecomeActive;
-(void) willResignActive;

-(void) didEnterBackground;
-(void) willEnterForeground;

+(NSString*) activityType;


@end


@protocol BSSpeechTimerMainScreenWireframeDelegate

-(void) wireframeRequestSceneRefresh:(BSSpeechTimerMainScreenWireframe*) wireframe;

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
