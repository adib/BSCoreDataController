//
//  BSSpeechTimerMainScreenWireframe.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 23/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import "BSSpeechTimerMainScreenWireframe.h"

#import "BSSpeechTimerDataController.h"

#import "BSSpeechTimerMainScreenViewController.h"
#import "BSSpeechTimerMainScreenPresenter.h"

#import "BSSpeechTimerPresenter.h"
#import "BSSpeechTimerViewController_Phone.h"
#import "BSSpeechTimerViewController_Pad.h"

#import "BSSpeechHistoryListViewController_Phone.h"
#import "BSSpeechHistoryListViewController_Pad.h"

#import "BSSpeechConfigViewController_Pad.h"
#import "BSSpeechConfigViewController_Phone.h"

#import "BSSettingsViewController_Phone.h"
#import "BSSettingsViewController_Pad.h"

#import "BSSpeechTypeSelectionViewControllerIOS_Phone.h"


#import "BSSpeechTimerLogic.h"
#import "BSSpeechHistoryLogic.h"
#import "BSSpeechConfigLogic.h"
#import "BSSpeechTypeEntity.h"

#import "BSBlockActionResponder.h"

#import "BSSpeechLogEntry.h"
#import "BSSimpleOratorIdentity.h"
#import "RouterSupport.h"

typedef enum {
    BSSpeechTimerMainScreenModePhone = 1,
    BSSpeechTimerMainScreenModePad
} BSSpeechTimerMainScreenMode;



@interface BSSpeechTimerMainScreenWireframe()<BSSpeechTimerRouter, BSSpeechTimerMainScreenRouter>

@property(nonatomic,readonly) id<NSCoding> sessionIdentifier;
@property(nonatomic,readonly) BSSpeechTimerDataController* dataController;

@property(nonatomic,readonly) BSSpeechTimerLogic* speechTimerLogic;

@property(nonatomic,readonly) BSSpeechHistoryLogic* speechHistoryLogic;

@property(nonatomic,readonly) BSSpeechConfigLogic* speechConfigLogic;
@end


@implementation BSSpeechTimerMainScreenWireframe

-(instancetype)initWithSessionIdentifier:(id<NSCoding>)sessionIdentifier dataController:(BSSpeechTimerDataController *)ctrl
{
    if(self = [super init]) {
        _sessionIdentifier = sessionIdentifier;
        _dataController = ctrl;
    }
    return self;
}


-(void) presentModalViewController:(UIViewController*) presentedCtrl fromViewController:(UIViewController*) sourceViewController modalRestorationIdentifier:(NSString*) modalRestorationIdentifier dismissHandler:(void (^_Nullable)(void)) dismissHandler;
{
    BSActionHandlerBlock doneHandler = ^void(id sender) {
        [sourceViewController dismissViewControllerAnimated:YES completion:^{
            if (dismissHandler) {
                dismissHandler();
            }
        }];
    };

    UINavigationController* navCtrl = [[UINavigationController alloc] initWithRootViewController:presentedCtrl];
    navCtrl.restorationIdentifier = modalRestorationIdentifier;

    if (@available(iOS 13.0, *)) {
        navCtrl.modalPresentationStyle = UIModalPresentationAutomatic;
    } else {
        // Fallback on earlier versions
        navCtrl.modalPresentationStyle = UIModalPresentationOverCurrentContext;
    }

    UIBarButtonItem* dismissButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone handler:doneHandler];
    presentedCtrl.navigationItem.rightBarButtonItem = dismissButton;
    
    [sourceViewController presentViewController:navCtrl animated:YES completion:nil];
}

// MARK: - Calculations

-(BSSpeechTimerMainScreenMode) modeForTraitCollection:(UITraitCollection*) traits
{
    UIUserInterfaceSizeClass horizontalSizeClass = traits.horizontalSizeClass;
    UIUserInterfaceSizeClass verticalSizeClass = traits.verticalSizeClass;
    
    if (horizontalSizeClass == UIUserInterfaceSizeClassRegular && verticalSizeClass == UIUserInterfaceSizeClassRegular) {
        // iPad full screen
        return BSSpeechTimerMainScreenModePad;
    } else if(horizontalSizeClass == UIUserInterfaceSizeClassRegular && verticalSizeClass == UIUserInterfaceSizeClassCompact) {
        // iPhone Plus landscape
        return BSSpeechTimerMainScreenModePhone;
    } else {
        // Assume iPhone size for everything else
        return BSSpeechTimerMainScreenModePhone;
    }
}

// MARK: - Factories

-(UIViewController*) newInitialViewControllerWithStateRestorationActivity:(NSUserActivity*) restorationActivity
{
    // TODO: handle restorationActivity
    BSSpeechTimerMainScreenViewController* ctrl = [BSSpeechTimerMainScreenViewController new];
    BSSpeechTimerMainScreenPresenter* presenter = [[BSSpeechTimerMainScreenPresenter alloc] initWithWireframe:self];
    presenter.lastActivity = restorationActivity;
    ctrl.presenter = presenter;
    ctrl.definesPresentationContext = YES;
    return ctrl;
}



-(BSSpeechTimerViewControllerIOS *) newSpeechTimerViewControllerForMode:(BSSpeechTimerMainScreenMode) mode
{
    BSSpeechTimerViewControllerIOS* ctrl = nil;
    switch (mode) {
    case BSSpeechTimerMainScreenModePad:
        ctrl = [BSSpeechTimerViewController_Pad new];
        break;
    case BSSpeechTimerMainScreenModePhone:
        ctrl = [BSSpeechTimerViewController_Phone new];
        ctrl.tabBarItem.title = NSLocalizedString(@"Timer", @"Tab Bar Item");
        ctrl.tabBarItem.image = [UIImage imageNamed:@"BSTimerTabBarIcon"];
        ctrl.tabBarItem.selectedImage = [UIImage imageNamed:@"BSTimerSelectedTabBarIcon"];
        break;
    }
    ctrl.presenter = [[BSSpeechTimerPresenter alloc] initWithLogic:self.speechTimerLogic router:self];
    ctrl.restorationIdentifier = BSSpeechTimerViewControllerRestorationIdentifier;
    return ctrl;
}


-(BSSpeechHistoryListViewControllerIOS *) newSpeechHistoryListViewControllerForMode:(BSSpeechTimerMainScreenMode) mode
{
    BSSpeechHistoryListViewControllerIOS* ctrl = nil;
    switch (mode) {
    case BSSpeechTimerMainScreenModePad:
        ctrl = [BSSpeechHistoryListViewController_Pad new];
        break;
    case BSSpeechTimerMainScreenModePhone:
        ctrl = [BSSpeechHistoryListViewController_Phone new];
        ctrl.tabBarItem = [[UITabBarItem alloc] initWithTabBarSystemItem:UITabBarSystemItemHistory tag:0];
        break;
    }
    ctrl.title = NSLocalizedString(@"Speech History",@"Tab Bar Item");
    ctrl.restorationIdentifier = BSSpeechHistoryListViewControllerRestorationIdentifier;
    ctrl.speechHistoryLogic = self.speechHistoryLogic;
    //_speechHistoryListViewController.speechHistoryLogic = _speechTimerDataController.speechHistoryLogic;
    return ctrl;
}



-(BSSpeechConfigViewControllerIOS *) newSpeechConfigViewControllerForMode:(BSSpeechTimerMainScreenMode) mode;
{
    BSSpeechConfigViewControllerIOS* ctrl = nil;
    switch (mode) {
    case BSSpeechTimerMainScreenModePad:
        ctrl = [BSSpeechConfigViewController_Pad new];
        break;
    case BSSpeechTimerMainScreenModePhone:
        ctrl = [BSSpeechConfigViewController_Phone new];
        ctrl.tabBarItem.image = [UIImage imageNamed:@"BSSpeechTypesTabBarIcon"];
        ctrl.tabBarItem.selectedImage = [UIImage imageNamed:@"BSSpeechTypesSelectedTabBarIcon"];
        break;
    }
    ctrl.title = NSLocalizedString(@"Speech Types",@"Tab Bar Item");
    ctrl.restorationIdentifier = BSSpeechConfigViewControllerRestorationIdentifier;
    ctrl.speechConfigLogic = self.speechConfigLogic;
    return ctrl;
}

-(BSSpeechTypeSelectionViewControllerIOS*) newSpeechTypeSelectionViewControllerForMode:(BSSpeechTimerMainScreenMode) mode;
{
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    BSSpeechTypeSelectionViewControllerIOS* selectionCtrl;
    switch(mode) {
    case BSSpeechTimerMainScreenModePad:
        selectionCtrl = [BSSpeechTypeSelectionViewControllerIOS new];
        break;
    case BSSpeechTimerMainScreenModePhone:
        selectionCtrl = [BSSpeechTypeSelectionViewControllerIOS_Phone new];
        break;;
    }
    selectionCtrl.speechTimerLogic = timerLogic;
    selectionCtrl.title = NSLocalizedString(@"Select Speech Type", @"Control Title");
    return selectionCtrl;
}


-(BSSettingsViewControllerIOS *) newSettingsViewControllerForMode:(BSSpeechTimerMainScreenMode) mode
{
    BSSettingsViewControllerIOS* ctrl;
    switch (mode) {
        case BSSpeechTimerMainScreenModePad:
            ctrl = [BSSettingsViewController_Pad new];
            break;
        case BSSpeechTimerMainScreenModePhone:
            ctrl = [BSSettingsViewController_Phone new];
            ctrl.tabBarItem.image = [UIImage imageNamed:@"BSSettingsTabBarIcon"];
            ctrl.tabBarItem.selectedImage = [UIImage imageNamed:@"BSSettingsSelectedTabBarIcon"];
            break;
    }
    ctrl.title = NSLocalizedString(@"Settings",@"Tab Bar Item");
    ctrl.restorationIdentifier = BSSettingsViewControllerRestorationIdentifier;
    return ctrl;
}

-(UINavigationController*) newModalNavigationControllerForMode:(BSSpeechTimerMainScreenMode) mode rootViewController:(UIViewController*) rootViewController restorationIdentifier:(NSString*) restorationIdentifier doneHandler:(BSActionHandlerBlock) doneHandler;
{
    UINavigationController* navCtrl = [[UINavigationController alloc] initWithRootViewController:rootViewController];
    navCtrl.restorationIdentifier = restorationIdentifier;

    if (@available(iOS 13.0, *)) {
        navCtrl.modalPresentationStyle = UIModalPresentationAutomatic;
    } else {
        // Fallback on earlier versions
        // TODO: use `mode` paraneter
        navCtrl.modalPresentationStyle = UIModalPresentationOverCurrentContext;
    }

    rootViewController.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone handler:doneHandler];
    return navCtrl;
}

// MARK: - Routing

// MARK: BSSpeechTimerRouter


-(void) showSelectSpeeechTypeFrom:(id<BSPresentationController>) sourceController selectionHandler:(void (^) (_Nullable id<BSSpeechTypeEntity> selectedSpeechType, _Nullable id<BSOratorIdentity> selectedOrator)) selectionHandler {
    UIViewController* sourceViewController = (UIViewController*) sourceController;
    if (![sourceViewController isKindOfClass:[UIViewController class]]) {
        return;
    }
    
    BSSpeechTimerMainScreenMode mode = [self modeForTraitCollection:sourceViewController.traitCollection];
    BSSpeechTypeSelectionViewControllerIOS* selectionCtrl = [self newSpeechTypeSelectionViewControllerForMode:mode];
    
    BSSpeechTypeSelectionViewControllerIOS __weak* weakSelectionCtrl = selectionCtrl;
    [self presentModalViewController:selectionCtrl fromViewController:sourceViewController modalRestorationIdentifier:BSSpeechTypeSelectionNavigationControllerRestorationID dismissHandler:^{
        BSSpeechTypeSelectionViewControllerIOS* strongSelectionCtrl = weakSelectionCtrl;
        if (!strongSelectionCtrl) {
            return;
        }
        id<BSSpeechTypeEntity> selectedSpeechType = strongSelectionCtrl.selectedSpeechTypeChanged ? strongSelectionCtrl.selectedSpeechType : nil;
        id<BSOratorIdentity> selectedOrator = strongSelectionCtrl.selectedOratorNameChanged
            ? [[BSSimpleOratorIdentity alloc] initWithOratorName:strongSelectionCtrl.selectedOratorName unifiedContactIdentifier:strongSelectionCtrl.selectedOratorUnifiedContactIdentifier]
            : nil;
        selectionHandler(selectedSpeechType, selectedOrator);
    }];
}


-(void) showSpeechHistoryFrom:(id<BSPresentationController>) sourceController
{
    UIViewController* sourceViewController = (UIViewController*) sourceController;
    if (![sourceViewController isKindOfClass:[UIViewController class]]) {
        return;
    }

    BSSpeechTimerMainScreenMode mode = [self modeForTraitCollection:sourceController.traitCollection];
    BSSpeechHistoryListViewControllerIOS* historyCtrl = [self newSpeechHistoryListViewControllerForMode:mode];
    [self presentModalViewController:historyCtrl fromViewController:sourceViewController modalRestorationIdentifier:BSSpeechHistoryNavigationControllerRestorationIdentifier dismissHandler:nil];
}


-(void) showSpeechConfigFrom:(id<BSPresentationController>) sourceController
{
    UIViewController* sourceViewController = (UIViewController*) sourceController;
    if (![sourceViewController isKindOfClass:[UIViewController class]]) {
        return;
    }

    BSSpeechTimerMainScreenMode mode = [self modeForTraitCollection:sourceController.traitCollection];
    BSSpeechConfigViewControllerIOS* configCtrl = [self newSpeechConfigViewControllerForMode:mode];

    [self presentModalViewController:configCtrl fromViewController:sourceViewController modalRestorationIdentifier:BSSpeechConfigNavigationControllerRestorationIdentifier dismissHandler:nil];
}


-(void) showSettingsFrom:(id<BSPresentationController>) sourceController
{
    UIViewController* sourceViewController = (UIViewController*) sourceController;
    if (![sourceViewController isKindOfClass:[UIViewController class]]) {
        return;
    }

    BSSpeechTimerMainScreenMode mode = [self modeForTraitCollection:sourceController.traitCollection];
    BSSettingsViewControllerIOS* settingsCtrl = [self newSettingsViewControllerForMode:mode];
        
    [self presentModalViewController:settingsCtrl fromViewController:sourceViewController modalRestorationIdentifier:BSSettingsNavigationControllerRestorationIdentifier dismissHandler:nil];
}

// MARK: BSSpeechTimerMainScreenRouter

-(UIViewController*) newContentViewControllerForActivity:(NSUserActivity* _Nullable) activity traits:(UITraitCollection*) traits
{
    // TODO: handle `activity`.
    BSSpeechTimerMainScreenMode mode = [self modeForTraitCollection:traits];
    switch (mode) {
        case BSSpeechTimerMainScreenModePad:
            return [self newSpeechTimerViewControllerForMode:mode];
            break;
        case BSSpeechTimerMainScreenModePhone: {
            BSSpeechHistoryListViewControllerIOS* speechHistoryListViewController = [self newSpeechHistoryListViewControllerForMode:mode];
            UINavigationController* speechHistoryNavigationController = [[UINavigationController alloc] initWithRootViewController:speechHistoryListViewController];
            speechHistoryNavigationController.tabBarItem.title = speechHistoryListViewController.title;

            speechHistoryNavigationController.restorationIdentifier = BSSpeechHistoryNavigationControllerRestorationIdentifier;
            
            BSSpeechConfigViewControllerIOS* speechConfigViewController = [self newSpeechConfigViewControllerForMode:mode];
            UINavigationController* speechConfigNavigationController = [[UINavigationController alloc] initWithRootViewController:speechConfigViewController];
            speechConfigNavigationController.tabBarItem.title = speechConfigNavigationController.title;
            speechConfigNavigationController.restorationIdentifier = BSSpeechConfigNavigationControllerRestorationIdentifier;
            
            BSSettingsViewControllerIOS* settingsViewController = [self newSettingsViewControllerForMode:mode];
            UINavigationController* settingsNavigationController = [[UINavigationController alloc] initWithRootViewController:settingsViewController];
            settingsNavigationController.title = settingsViewController.title;
            settingsNavigationController.tabBarItem.title = settingsViewController.title;
            settingsNavigationController.restorationIdentifier = BSSettingsNavigationControllerRestorationIdentifier;
            
            BSSpeechTimerViewControllerIOS* speechTimerViewController = [self newSpeechTimerViewControllerForMode:mode];
            UITabBarController* mainTabBar = [UITabBarController new];
            mainTabBar.restorationIdentifier = BSMainTabBarController;
            mainTabBar.viewControllers = @[
                speechTimerViewController,
                speechHistoryNavigationController,
                speechConfigNavigationController,
                settingsNavigationController
            ];

            return mainTabBar;
        }   break;
    }
}


// MARK: - Property Access

@synthesize sessionIdentifier = _sessionIdentifier;

@synthesize dataController = _dataController;

@synthesize speechTimerLogic = _speechTimerLogic;

-(BSSpeechTimerLogic *)speechTimerLogic
{
    if (!_speechTimerLogic) {
        // ensure speech types are configured
        [self speechConfigLogic];
        _speechTimerLogic = [self.dataController newSpeechTimerLogic];
    }
    return _speechTimerLogic;
}

@synthesize speechHistoryLogic = _speechHistoryLogic;

-(BSSpeechHistoryLogic *)speechHistoryLogic
{
    if(!_speechHistoryLogic) {
        _speechHistoryLogic = [self.dataController newSpeechHistoryLogic];
    }
    return _speechHistoryLogic;
}


@synthesize speechConfigLogic = _speechConfigLogic;

-(BSSpeechConfigLogic *)speechConfigLogic
{
    if (!_speechConfigLogic) {
        _speechConfigLogic = [self.dataController newSpeechConfigLogic];
        [_speechConfigLogic setupSpeechTypes];
        [_speechConfigLogic cleanupSpeechTypes];
    }
    return _speechConfigLogic;
}

@end


NSString* const BSSpeechTimerViewControllerRestorationIdentifier = @"BSSpeechTimerViewControllerRestorationIdentifier";
NSString* const BSSpeechHistoryListViewControllerRestorationIdentifier = @"BSSpeechHistoryListViewControllerRestorationIdentifier";
NSString* const BSSpeechConfigViewControllerRestorationIdentifier = @"BSSpeechConfigViewControllerRestorationIdentifier";
NSString* const BSSettingsViewControllerRestorationIdentifier = @"BSSettingsViewControllerRestorationIdentifier";

NSString* const BSSpeechHistoryNavigationControllerRestorationIdentifier = @"BSSpeechHistoryNavigationControllerRestorationIdentifier";
NSString* const BSSpeechConfigNavigationControllerRestorationIdentifier = @"BSSpeechConfigNavigationControllerRestorationIdentifier";
NSString* const BSSettingsNavigationControllerRestorationIdentifier = @"BSSettingsNavigationControllerRestorationIdentifier";

NSString* const BSSpeechTypeSelectionNavigationControllerRestorationID = @"BSSpeechTypeSelectionNavigationControllerRestorationID";

NSString* const BSMainTabBarController = @"BSMainTabBarController";

