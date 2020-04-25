//
//  BSSpeechTimerMainScreenSceneDelegate.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 23/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <UIKit/UIKit.h>

@class BSSpeechTimerDataController;

NS_ASSUME_NONNULL_BEGIN

@interface BSSpeechTimerMainScreenSceneDelegate : NSObject<UISceneDelegate>

-(void) setupMainWindowForScreen:(UIScreen*) screen dataController:(BSSpeechTimerDataController*) dataController;

@end

extern NSString* const BSSpeechTimerSceneDataController;

NS_ASSUME_NONNULL_END

