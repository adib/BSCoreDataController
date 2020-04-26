//
//  BSTimerDisplaySceneDelegate.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 26/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <UIKit/UIKit.h>

@class BSSpeechTimerDataController;

NS_ASSUME_NONNULL_BEGIN

@interface BSTimerDisplaySceneDelegate : NSObject<UISceneDelegate>

+(void) setDataController:(BSSpeechTimerDataController*) dataController;

@end

extern NSString* const BSTimerDisplaySceneConfiguration;

NS_ASSUME_NONNULL_END
