//
//  BSSpeechTimerMainScreenWireframe.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 23/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <UIKit/UIKit.h>

@class BSSpeechConfigLogic;
@class BSSpeechTimerLogic;
@class BSSpeechHistoryLogic;
@class BSSpeechTimerDataController;

@class BSSpeechTimerViewControllerIOS;

@protocol BSSpeechTypeEntity;
@protocol BSOratorIdentity;
@protocol BSViewController;
@protocol BSPresentationController;

NS_ASSUME_NONNULL_BEGIN

@interface BSSpeechTimerMainScreenWireframe : NSObject


-(instancetype) initWithSessionIdentifier:(id<NSCoding>) sessionIdentifier dataController:(BSSpeechTimerDataController*) ctrl;

-(UIViewController*) newInitialViewControllerWithStateRestorationActivity:(NSUserActivity* _Nullable) activity;

-(UIViewController*) newContentViewControllerForActivity:(NSUserActivity* _Nullable) activity traits:(UITraitCollection*) traits;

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
