//
//  BSSpeechTimerMainScreenWireframe.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 23/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <UserNotifications/UserNotifications.h>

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
#import "BSSpeechTimerMemento.h"

#import "BSSpeechHistoryLogic.h"
#import "BSSpeechConfigLogic.h"
#import "BSSpeechTypeEntity.h"

#import "BSBlockActionResponder.h"

#import "BSSpeechLogEntry.h"
#import "BSSimpleOratorIdentity.h"
#import "RouterSupport.h"

#import "SpeechTimerConstants.h"

typedef enum {
    BSSpeechTimerMainScreenModePhone = 1,
    BSSpeechTimerMainScreenModePad
} BSSpeechTimerMainScreenMode;


typedef enum {
    BSSpeechTimerMainScreenActivityUnknown,
    BSSpeechTimerMainScreenActivityTiming,
    BSSpeechTimerMainScreenActivitySelectSpeechType,
    BSSpeechTimerMainScreenActivitySpeechHistory,
    BSSpeechTimerMainScreenActivitySpeechConfig,
    BSSpeechTimerMainScreenActivitySettings
} BSSpeechTimerMainScreenActivity;


typedef enum {
    BSSpeechTimerTabBarTagUnknown,
    BSSpeechTimerTabBarTagTimer,
    BSSpeechTimerTabBarTagHistory,
    BSSpeechTimerTabBarTagSpeechTypes,
    BSSpeechTimerTabBarTagSettings
} BSSpeechTimerTabBarTag;


@interface BSSpeechTimerMainScreenWireframe()<BSSpeechTimerRouter, BSSpeechTimerMainScreenRouter, UITabBarControllerDelegate, NSUserActivityDelegate>

@property(nonatomic,readonly) BSSpeechTimerDataController* dataController;

@property(nonatomic,readonly) BSSpeechTimerLogic* speechTimerLogic;

@property(nonatomic,readonly) BSSpeechHistoryLogic* speechHistoryLogic;

@property(nonatomic,readonly) BSSpeechConfigLogic* speechConfigLogic;

@property (nonatomic, readonly) NSMapTable<id,BSActionHandlerBlock>* doneHandlers;

@property (nonatomic) BSSpeechTimerMainScreenActivity currentActivity;

@end

extern NSString* const BSSpeechTimerLogicMementoDataKey;
extern NSString* const BSSpeechTimerMainScreenActivityKey;


@implementation BSSpeechTimerMainScreenWireframe

-(instancetype)initWithSessionIdentifier:(NSString*)sessionIdentifier dataController:(BSSpeechTimerDataController *)ctrl
{
    if(self = [super init]) {
        _sessionIdentifier = sessionIdentifier;
        _dataController = ctrl;
        NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
        [nc addObserver:self
               selector:@selector(documentAvailable:) name:BSSpeechTimerDataAvailableNotification object:nil];
    }
    return self;
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}


-(void) presentModalViewController:(UIViewController*) presentedCtrl fromViewController:(UIViewController*) sourceViewController modalRestorationIdentifier:(NSString*) modalRestorationIdentifier dismissHandler:(void (^_Nullable)(void)) dismissHandler;
{
    BSActionHandlerBlock doneHandler = ^void(id sender) {
        [sourceViewController dismissViewControllerAnimated:YES completion:^{
            if (dismissHandler) {
                dismissHandler();
            }
            [self didActivateViewController:sourceViewController];
        }];
    };

    UINavigationController* navCtrl = [[UINavigationController alloc] initWithRootViewController:presentedCtrl];
    navCtrl.restorationIdentifier = modalRestorationIdentifier;
    navCtrl.modalPresentationStyle = presentedCtrl.modalPresentationStyle;

    UIBarButtonItem* dismissButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(handleDone:)];
    [self.doneHandlers setObject:doneHandler forKey:dismissButton];
    presentedCtrl.navigationItem.rightBarButtonItem = dismissButton;
    BOOL shouldAnimate = sourceViewController.viewIfLoaded.window != nil;
    
    [sourceViewController presentViewController:navCtrl animated:shouldAnimate completion:^{
        [self didActivateViewController:presentedCtrl];
    }];
}



-(void) restoreFromActivity:(NSUserActivity*) activity;
{
    self.userActivity = activity;
    BSSpeechTimerLogic* timerLogic = self.speechTimerLogic;
    NSDictionary* activityInfo = activity.userInfo;
    if (timerLogic) {
        NSData* mementoData = activityInfo[BSSpeechTimerLogicMementoDataKey];
        if (mementoData) {
            BSSpeechTimerMemento* memento = nil;
            NSError* unarchiveError = nil;
            if (@available(iOS 11.0, macOS 10.13, *)) {
                memento = [NSKeyedUnarchiver unarchivedObjectOfClass:[BSSpeechTimerMemento class] fromData:mementoData error:&unarchiveError];
                //mementoData = [NSKeyedArchiver archivedDataWithRootObject:memento requiringSecureCoding:YES error:&archiveError];
            } else {
                // Fallback on earlier versions
                memento = [NSKeyedUnarchiver unarchiveObjectWithData:mementoData];
            }
            if (unarchiveError) {
                DDLogError(@"Error restoring activity: %@", unarchiveError);
            }
            if (memento) {
                timerLogic.memento = memento;
            }
        }
    }
    NSNumber* activityMode = activityInfo[BSSpeechTimerMainScreenActivityKey];
    if ([activityMode isKindOfClass:[NSNumber class]]) {
        self.currentActivity = (BSSpeechTimerMainScreenActivity) [activityMode intValue];
    }
}


-(void) didActivateViewController:(UIViewController*) viewController
{
    // This doesn't work for since `viewcontroller` is likely UINavigationController
    if ([viewController isKindOfClass:[BSSpeechTimerViewControllerIOS class]]) {
        self.currentActivity = BSSpeechTimerMainScreenActivityTiming;
    } else if([viewController isKindOfClass:[BSSpeechHistoryListViewControllerIOS class]]) {
        self.currentActivity = BSSpeechTimerMainScreenActivitySpeechHistory;
    } else if([viewController isKindOfClass:[BSSpeechConfigViewControllerIOS class]]) {
        self.currentActivity = BSSpeechTimerMainScreenActivitySpeechConfig;
    } else if([viewController isKindOfClass:[BSSettingsViewControllerIOS class]]) {
        self.currentActivity = BSSpeechTimerMainScreenActivitySettings;
    } else if([viewController isKindOfClass:[BSSpeechTypeSelectionViewControllerIOS class]]){
        self.currentActivity = BSSpeechTimerMainScreenActivitySelectSpeechType;
    }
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
    ctrl.presenter = presenter;
    ctrl.definesPresentationContext = YES;
    if (restorationActivity) {
        [self restoreFromActivity:restorationActivity];
    }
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
            ctrl.tabBarItem.tag = BSSpeechTimerTabBarTagTimer;
            break;
    }
    BSSpeechTimerPresenter* presenter = [[BSSpeechTimerPresenter alloc] initWithLogic:self.speechTimerLogic router:self];
    ctrl.presenter = presenter;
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
    ctrl.modalPresentationStyle = UIModalPresentationFormSheet;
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
    ctrl.modalPresentationStyle = UIModalPresentationFormSheet;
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
    selectionCtrl.modalPresentationStyle = UIModalPresentationFormSheet;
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
    //ctrl.restorationIdentifier = BSSettingsViewControllerRestorationIdentifier;
    ctrl.modalPresentationStyle = UIModalPresentationFormSheet;
    return ctrl;
}


// MARK: - Routing

// MARK: BSSpeechTimerRouter


-(void) showSelectSpeeechTypeFrom:(id<BSPresentationController>) sourceController selectionHandler:(void (^) (_Nullable id<BSSpeechTypeEntity> selectedSpeechType, _Nullable id<BSOratorIdentity> selectedOrator)) selectionHandler {
    UIViewController* sourceViewController = (UIViewController*) sourceController;
    if (![sourceViewController isKindOfClass:[UIViewController class]]) {
        return;
    }
    
    void (^speechTypeSelectionBlock)(void) = ^{
        self.currentActivity = BSSpeechTimerMainScreenActivitySelectSpeechType;
        
        BSSpeechTimerMainScreenMode mode = [self modeForTraitCollection:sourceViewController.traitCollection];
        BSSpeechTypeSelectionViewControllerIOS* selectionCtrl = [self newSpeechTypeSelectionViewControllerForMode:mode];
        
        BSSpeechTypeSelectionViewControllerIOS __weak* weakSelectionCtrl = selectionCtrl;
        [self presentModalViewController:selectionCtrl fromViewController:sourceViewController modalRestorationIdentifier:BSSpeechTypeSelectionNavigationControllerRestorationID dismissHandler:^{
            self.currentActivity = BSSpeechTimerMainScreenActivityTiming;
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
    };
    if (@available(iOS 10.0, macOS 10.14, *)) {
        // TODO: move the notification permission request into an on-boarding dialog.
        [[UNUserNotificationCenter currentNotificationCenter] requestAuthorizationWithOptions:UNAuthorizationOptionSound | UNAlertStyleBanner completionHandler:^(BOOL granted, NSError * _Nullable error) {
            DDLogDebug(@"Authorization granted: %d error: %@", granted,error);
            dispatch_async(dispatch_get_main_queue(), speechTypeSelectionBlock);
         }];
    } else {
        speechTypeSelectionBlock();
    }
}


-(void) showSpeechHistoryFrom:(id<BSPresentationController>) sourceController
{
    UIViewController* sourceViewController = (UIViewController*) sourceController;
    if (![sourceViewController isKindOfClass:[UIViewController class]]) {
        return;
    }
    self.currentActivity = BSSpeechTimerMainScreenActivitySpeechHistory;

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

// MARK: Action Handlers

-(void)handleDone:(id)sender
{
    BSActionHandlerBlock doneHandler = [self.doneHandlers objectForKey:sender];
    if (!doneHandler) {
        return;
    }
    doneHandler(sender);
    [self.doneHandlers removeObjectForKey:sender];
}

// MARK: BSSpeechTimerMainScreenRouter

-(UIViewController*) newContentViewControllerForTraits:(UITraitCollection*) traits replacingViewController:(UIViewController* _Nullable) oldContent;
{
    BSSpeechTimerMainScreenMode mode = [self modeForTraitCollection:traits];
    BSSpeechTimerViewControllerIOS* speechTimerViewController = [self newSpeechTimerViewControllerForMode:mode];

    UIViewController* newContentViewController = nil;
    switch (mode) {
        case BSSpeechTimerMainScreenModePad:
            // TODO: show the modal dialogs based on current activity? Maybe in the future.
            // Problem is we can't show the modal dialogs here.
            newContentViewController = speechTimerViewController;
            break;
        case BSSpeechTimerMainScreenModePhone: {

            BSSpeechHistoryListViewControllerIOS* speechHistoryListViewController = [self newSpeechHistoryListViewControllerForMode:mode];
            UINavigationController* speechHistoryNavigationController = [[UINavigationController alloc] initWithRootViewController:speechHistoryListViewController];
            speechHistoryNavigationController.tabBarItem.title = speechHistoryListViewController.title;
            speechHistoryNavigationController.tabBarItem.tag = BSSpeechTimerTabBarTagHistory;

            //speechHistoryNavigationController.restorationIdentifier = BSSpeechHistoryNavigationControllerRestorationIdentifier;
            
            BSSpeechConfigViewControllerIOS* speechConfigViewController = [self newSpeechConfigViewControllerForMode:mode];
            UINavigationController* speechConfigNavigationController = [[UINavigationController alloc] initWithRootViewController:speechConfigViewController];
            speechConfigNavigationController.tabBarItem.title = speechConfigNavigationController.title;
            speechConfigNavigationController.tabBarItem.tag = BSSpeechTimerTabBarTagSpeechTypes;
            //speechConfigNavigationController.restorationIdentifier = BSSpeechConfigNavigationControllerRestorationIdentifier;
            
            BSSettingsViewControllerIOS* settingsViewController = [self newSettingsViewControllerForMode:mode];
            UINavigationController* settingsNavigationController = [[UINavigationController alloc] initWithRootViewController:settingsViewController];
            settingsNavigationController.title = settingsViewController.title;
            settingsNavigationController.tabBarItem.title = settingsViewController.title;
            settingsNavigationController.tabBarItem.tag = BSSpeechTimerTabBarTagSettings;
            //settingsNavigationController.restorationIdentifier = BSSettingsNavigationControllerRestorationIdentifier;
            
            UITabBarController* mainTabBar = [UITabBarController new];
            mainTabBar.restorationIdentifier = BSMainTabBarController;
            mainTabBar.delegate = self;
            mainTabBar.viewControllers = @[
                speechTimerViewController,
                speechHistoryNavigationController,
                speechConfigNavigationController,
                settingsNavigationController
            ];
            switch (self.currentActivity) {
                case BSSpeechTimerMainScreenActivityTiming:
                    mainTabBar.selectedIndex = 0;
                    break;
                case BSSpeechTimerMainScreenActivitySpeechHistory:
                    mainTabBar.selectedIndex = 1;
                    break;
                case BSSpeechTimerMainScreenActivitySpeechConfig:
                    mainTabBar.selectedIndex = 2;
                    break;
                case BSSpeechTimerMainScreenActivitySettings:
                    mainTabBar.selectedIndex = 3;
                    break;
                case BSSpeechTimerMainScreenActivitySelectSpeechType:
                    mainTabBar.selectedIndex = 0;
                    //[speechTimerViewController.presenter showSpeechTypeSelectionFrom:speechTimerViewController];
                    break;
                default:
                    break;
            }
            newContentViewController = mainTabBar;
        }   break;
    }
    if (oldContent) {
        if (oldContent.presentedViewController) {
            [oldContent dismissViewControllerAnimated:NO completion:nil];
            UIBarButtonItem* rightBarButtonItem = oldContent.navigationItem.rightBarButtonItem;
            if (rightBarButtonItem) {
                [self.doneHandlers removeObjectForKey:rightBarButtonItem];
            }
        }
    }
    return newContentViewController;
}

// MARK: - UITabBarControllerDelegate

- (void)tabBarController:(UITabBarController *)tabBarController didSelectViewController:(UIViewController *)selectedViewController;
{
    switch (selectedViewController.tabBarItem.tag) {
        case BSSpeechTimerTabBarTagTimer:
            self.currentActivity = BSSpeechTimerMainScreenActivityTiming;
            break;
        case BSSpeechTimerTabBarTagHistory:
            self.currentActivity = BSSpeechTimerMainScreenActivitySpeechHistory;
            break;
        case BSSpeechTimerTabBarTagSpeechTypes:
            self.currentActivity = BSSpeechTimerMainScreenActivitySpeechConfig;
            break;
        case BSSpeechTimerTabBarTagSettings:
            self.currentActivity = BSSpeechTimerMainScreenActivitySettings;
            break;
        default:
            break;
    }
}


// MARK: - NSUserActivityDelegate

- (void)userActivityWillSave:(NSUserActivity *)userActivity;
{
    BSSpeechTimerMemento* timerMemento = self.speechTimerLogic.memento;
    NSMutableDictionary* activityInfo = [NSMutableDictionary new];
    if (timerMemento) {
        NSError* archiveError = nil;
        NSData* mementoData;
        if (@available(iOS 11.0, macOS 10.13, *)) {
            mementoData = [NSKeyedArchiver archivedDataWithRootObject:timerMemento requiringSecureCoding:YES error:&archiveError];
        } else {
            // Fallback on earlier versions
            mementoData = [NSKeyedArchiver archivedDataWithRootObject:timerMemento];
        }
        if (archiveError) {
            DDLogError(@"Error archiving activity: %@", archiveError);
        } else {
            activityInfo[BSSpeechTimerLogicMementoDataKey] = mementoData;
        }
    }
    activityInfo[BSSpeechTimerMainScreenActivityKey] = @(self.currentActivity);
    [userActivity addUserInfoEntriesFromDictionary:activityInfo];
}

// MARK: - Notification Handlers

-(void) documentAvailable:(NSNotification*) notification
{
    BSSpeechConfigLogic* configLogic = self.speechConfigLogic;
    [configLogic setupSpeechTypes];
    [configLogic cleanupSpeechTypes];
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
    }
    return _speechConfigLogic;
}

@synthesize doneHandlers = _doneHandlers;


-(NSMapTable<id,BSActionHandlerBlock> *)doneHandlers
{
    if (!_doneHandlers) {
        // Use weak-to-strong map because modal dialogs can be dismissed via other ways than the `done` button.
        // (i.e. by swiping it down.
        _doneHandlers = [NSMapTable weakToStrongObjectsMapTable];
    }
    return _doneHandlers;
}

@synthesize userActivity = _userActivity;

-(NSUserActivity *)userActivity
{
    if (!_userActivity) {
        _userActivity = [[NSUserActivity alloc] initWithActivityType:[[self class] activityType]];
        _userActivity.title = NSLocalizedString(@"Timing Speech", @"User Activity Title");
        _userActivity.delegate = self;
    }
    return _userActivity;
}

-(void)setUserActivity:(NSUserActivity *)userActivity
{
    if (_userActivity != userActivity) {
        if ([[[self class] activityType] isEqual:userActivity.activityType]) {
            _userActivity = userActivity;
            _userActivity.delegate = self;
        } else {
            DDLogError(@"Unknown activity type for: %@", userActivity);
        }
    }
}

+(NSString*) activityType
{
    return  @"com.basilsalad.speechtimer.activity.main-screen";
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


NSString* const BSSpeechTimerLogicMementoDataKey = @"com.basilsalad.speechtimer.memento.timer-logic";

NSString* const BSSpeechTimerMainScreenActivityKey = @"com.basilsalad.speechtimer.activity.main-screen";

