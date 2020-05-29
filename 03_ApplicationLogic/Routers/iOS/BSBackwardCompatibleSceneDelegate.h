//
//  BSBackwardCompatibleSceneDelegate.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 27/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <Foundation/Foundation.h>

@class UIScreen;

NS_ASSUME_NONNULL_BEGIN

@protocol BSBackwardCompatibleSceneDelegate

-(void) setupWindowForScreen:(UIScreen*) screen stateRestorationActivity:(NSUserActivity* _Nullable) userActivity;

-(void) cleanupWindow;

@end


NS_ASSUME_NONNULL_END
