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

-(UISceneActivationConditions* _Nullable) newSceneActivationConditions API_AVAILABLE(ios(13.0));

@end


@protocol BSSpeechTimerMainScreenWireframeDelegate

-(void) wireframeRequestSceneRefresh:(BSSpeechTimerMainScreenWireframe*) wireframe;

@end


NS_ASSUME_NONNULL_END
