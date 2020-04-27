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

BSSpeechTimerDataController* BSSpeechTimerMainScreenSceneDelegate_dataController = nil;

@implementation BSSpeechTimerMainScreenSceneDelegate

-(void) configureWindowWithSessionIdentifier:(id<NSCoding>) sessionIdentifier restorationActivity:(NSUserActivity* _Nullable) activity
{
    BSSpeechTimerDataController* dataController = [[self class] dataController];
    BSSpeechTimerMainScreenWireframe* wireframe = [[BSSpeechTimerMainScreenWireframe alloc] initWithSessionIdentifier:sessionIdentifier dataController:dataController];
    self.wireframe = wireframe;
    self.window.rootViewController = [wireframe newInitialViewControllerWithStateRestorationActivity:activity];
}

-(void) setupMainWindowForScreen:(UIScreen*) screen;
{
    CGRect screenBounds = [screen bounds];
    UIWindow* window = [[UIWindow alloc] initWithFrame:screenBounds];
    window.screen = screen;
    self.window = window;
    
    [self configureWindowWithSessionIdentifier:[NSUUID UUID] restorationActivity:nil];
    [window makeKeyAndVisible];
}


// MARK: - Properties

@synthesize window = _window;

@synthesize wireframe = _wireframe;


+(void)setDataController:(BSSpeechTimerDataController *)dataController
{
    BSSpeechTimerMainScreenSceneDelegate_dataController = dataController;
}


+(BSSpeechTimerDataController*) dataController
{
    return BSSpeechTimerMainScreenSceneDelegate_dataController;
}

// TODO: UI Restoration?

// MARK: - UISceneDelegate

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions API_AVAILABLE(ios(13.0));
{
    if([scene isKindOfClass:[UIWindowScene class]]) {
        UIWindowScene* windowScene = (UIWindowScene*) scene;
        UIWindow* window = [[UIWindow alloc] initWithWindowScene:windowScene];
        self.window = window;
        [self configureWindowWithSessionIdentifier:session.persistentIdentifier  restorationActivity:session.stateRestorationActivity];
        [window makeKeyAndVisible];
    }
}

- (void)sceneDidDisconnect:(UIScene *)scene API_AVAILABLE(ios(13.0));
{
    if([scene isKindOfClass:[UIWindowScene class]]) {
        self.window = nil;
        self.wireframe = nil;
    }
}

// TODO: autosave on backgrounding.


@end


NSString* const BSSpeechTimerMainScreenSceneConfiguration = @"com.basilsalad.speechtimer.scene.default";

