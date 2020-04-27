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
#import "BSUserInterfaceDefaults.h"

@interface BSSpeechTimerMainScreenSceneDelegate()

@property (nonatomic, strong, nullable) UIWindow* window;

@property (nonatomic, strong, nullable) BSSpeechTimerMainScreenWireframe* wireframe;

@end

BSSpeechTimerDataController* BSSpeechTimerMainScreenSceneDelegate_dataController = nil;

@implementation BSSpeechTimerMainScreenSceneDelegate

-(void) configureWindowWithSessionIdentifier:(id<NSCoding>) sessionIdentifier restorationActivity:(NSUserActivity* _Nullable) activity
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    UIWindow* window = self.window;
    window.backgroundColor = params[@"defaultBackgroundColor"];
    window.opaque = YES;
    window.tintColor = params[@"tintColor"];
    
    BSSpeechTimerDataController* dataController = [[self class] dataController];
    BSSpeechTimerMainScreenWireframe* wireframe = [[BSSpeechTimerMainScreenWireframe alloc] initWithSessionIdentifier:sessionIdentifier dataController:dataController];
    window.rootViewController = [wireframe newInitialViewControllerWithStateRestorationActivity:activity];
    self.wireframe = wireframe;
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



// MARK: - BSBackwardCompatibleSceneDelegate

-(void) setupWindowForScreen:(UIScreen*) screen;
{
    CGRect screenBounds = [screen bounds];
    UIWindow* window = [[UIWindow alloc] initWithFrame:screenBounds];
    window.screen = screen;
    self.window = window;
    
    [self configureWindowWithSessionIdentifier:[NSUUID UUID] restorationActivity:nil];
    [window makeKeyAndVisible];
}


-(void) cleanupWindow
{
    self.window = nil;
    self.wireframe = nil;
}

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
        [self cleanupWindow];
    }
}

// TODO: autosave on backgrounding.


@end


NSString* const BSSpeechTimerMainScreenSceneConfiguration = @"com.basilsalad.speechtimer.scene.default";

