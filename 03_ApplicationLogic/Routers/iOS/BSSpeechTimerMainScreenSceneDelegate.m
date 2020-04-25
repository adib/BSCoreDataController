//
//  BSSpeechTimerMainScreenSceneDelegate.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 23/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import "BSSpeechTimerMainScreenSceneDelegate.h"
#import "BSSpeechTimerMainScreenWireframe.h"

#import "BSSpeechTimerDataController.h"

@interface BSSpeechTimerMainScreenSceneDelegate()

@property (nonatomic, strong, nullable) UIWindow* window;

@property (nonatomic, strong, nullable) BSSpeechTimerMainScreenWireframe* wireframe;

@end

@implementation BSSpeechTimerMainScreenSceneDelegate

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions API_AVAILABLE(ios(13.0));
{
    if([scene isKindOfClass:[UIWindowScene class]]) {
        UIWindowScene* windowScene = (UIWindowScene*) scene;
        UIWindow* window = [[UIWindow alloc] initWithWindowScene:windowScene];
        BSSpeechTimerDataController* dataController = [session.userInfo objectForKey:BSSpeechTimerSceneDataController];
        if ([dataController isKindOfClass:[BSSpeechTimerDataController class]]) {
            BSSpeechTimerMainScreenWireframe* wireframe = [[BSSpeechTimerMainScreenWireframe alloc] initWithSessionIdentifier:session.persistentIdentifier dataController:dataController];
            self.wireframe = wireframe;
            window.rootViewController = [wireframe newInitialViewControllerWithStateRestorationActivity:session.stateRestorationActivity];
            [window makeKeyAndVisible];
        }
        self.window = window;
    }
}

- (void)sceneDidDisconnect:(UIScene *)scene API_AVAILABLE(ios(13.0));
{
    if([scene isKindOfClass:[UIWindowScene class]]) {
        self.window = nil;
        self.wireframe = nil;
    }
    
}

@synthesize window = _window;

@synthesize wireframe = _wireframe;

// TODO: UI Restoration?

@end


NSString* const BSSpeechTimerSceneDataController = @"com.basilsalad.speech-timer.scene.dataController";
