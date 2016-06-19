//
//  BSSpeechTimerViewController_Pad.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 01-07-13.
//
//
#import <iAd/iAd.h>

#import "FoundationAdditions.h"
#import "BSTimeIntervalView.h"

#import "BSAdvertisingManager.h"

#import "UIExtras.h"
#import "BSSpeechTypeSelectionViewControllerIOS.h"
#import "BSSpeechTimerLogic.h"
#import "BSUserInterfaceDefaults.h"
#import "BSSpeechTimerViewController_Pad.h"
#import "BSSpeechTimerViewControllerIOS_Private.h"

#import "BSSpeechHistoryListViewController_Pad.h"
#import "BSSpeechConfigViewController_Pad.h"
#import "BSSettingsViewController_Pad.h"



@interface BSSpeechTimerViewController_Pad ()<UIPopoverPresentationControllerDelegate>

@property (nonatomic,strong) NSArray* portraitSpecificLayoutConstraints;
@property (nonatomic,strong) NSArray* landscapeSpecificLayoutConstraints;

@property (nonatomic,weak) UIPopoverPresentationController* selectSpeechTypePopover;

@property (nonatomic,strong) NSArray* adViewLayoutConstraints;

@end

@implementation BSSpeechTimerViewController_Pad


-(void) presentInPopover:(UIViewController*) contentCtrl fromSender:(id) sender
{
    contentCtrl.modalPresentationStyle = UIModalPresentationPopover;
    if([sender isKindOfClass:[UIView class]]) {
        UIView* sourceView = sender;
        UIPopoverPresentationController* popoverCtrl = contentCtrl.popoverPresentationController;
        popoverCtrl.sourceView = sourceView;
        popoverCtrl.sourceRect = [sourceView bounds];
        popoverCtrl.delegate = self;
    }
    [self  presentViewController:contentCtrl animated:YES completion:nil];

}

#pragma mark UIViewController

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

-(void)loadView
{
    [super loadView];

    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

    UIView* view = self.containerView;
    UILabel* timerIndicatorGreenLabel = self.timerIndicatorGreenLabel;
    UILabel* timerIndicatorYellowLabel = self.timerIndicatorYellowLabel;
    UILabel* timerIndicatorRedLabel = self.timerIndicatorRedLabel;
    BSTimeIntervalView* timeIntervalView = self.timeIntervalView;
    UIProgressView* timerProgressView = self.timerProgressView;
    UILabel* timerProgressStopLabel = self.timerProgressStopLabel;
    UIButton* speechTypeSelectionButton = self.speechTypeSelectionButton;
    UIButton* startButton = self.startButton;
    UIButton* stopButton = self.stopButton;
    UIButton* flagTriggerButton = self.flagTriggerButton;

    // The TV-Out view controller doesn't have these subviews.
    [view addSubview:timerProgressView];
    [view addSubview:timerProgressStopLabel];
    [view addSubview:speechTypeSelectionButton];
    [view addSubview:startButton];
    [view addSubview:stopButton];
    [view addSubview:flagTriggerButton];

    
    UIButton* speechTypeListButton = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButton* speechHistoryListButton = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButton* settingsButton = [UIButton buttonWithType:UIButtonTypeSystem];
    
    [speechHistoryListButton addTarget:self action:@selector(onSpeechHistoryButton:) forControlEvents:UIControlEventTouchUpInside];
    [speechTypeListButton addTarget:self action:@selector(onSpeechTypeListButton:) forControlEvents:UIControlEventTouchUpInside];
    [settingsButton addTarget:self action:@selector(onSettingsButton:) forControlEvents:UIControlEventTouchUpInside];
    
    self.speechTypeListButton = speechTypeListButton;
    self.speechHistoryListButton = speechHistoryListButton;
    self.speechTypeSelectionButton = speechTypeSelectionButton;
    
    UIColor* defaultTextColor = params[@"defaultTextColor"];
    UIColor* defaultButtonBackgroundColor = params[@"defaultButtonBackgroundColor"];

    speechHistoryListButton.backgroundColor = defaultButtonBackgroundColor;
    speechTypeListButton.backgroundColor = defaultButtonBackgroundColor;
    settingsButton.backgroundColor = defaultButtonBackgroundColor;
    
    [speechHistoryListButton setTitleColor:defaultTextColor forState:UIControlStateNormal];
    [speechTypeListButton setTitleColor:defaultTextColor forState:UIControlStateNormal];
    [settingsButton setTitleColor:defaultTextColor forState:UIControlStateNormal];
    
    [speechHistoryListButton setTitle:NSLocalizedString(@"History", @"Timer Control") forState:UIControlStateNormal];
    [speechTypeListButton setTitle:NSLocalizedString(@"Speech Types", @"Timer Control") forState:UIControlStateNormal];
    [settingsButton setTitle:NSLocalizedString(@"Settings",@"Timer Control") forState:UIControlStateNormal];
    
    [view addSubview:speechTypeListButton];
    [view addSubview:speechHistoryListButton];
    [view addSubview:settingsButton];
    
    self.edgesForExtendedLayout = UIRectEdgeNone;
    NSDictionary* layoutMetrics = [params layoutMetrics];
    
    NSMutableArray* portraitSpecificLayoutConstraints = [NSMutableArray new];
    NSMutableArray* landscapeSpecificLayoutConstraints = [NSMutableArray new];
    self.portraitSpecificLayoutConstraints = portraitSpecificLayoutConstraints;
    self.landscapeSpecificLayoutConstraints = landscapeSpecificLayoutConstraints;
    
    NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,timerIndicatorGreenLabel,timerIndicatorYellowLabel,timerIndicatorRedLabel,timeIntervalView,timerProgressView,timerProgressStopLabel,speechTypeSelectionButton,startButton,stopButton,flagTriggerButton,speechTypeListButton,speechHistoryListButton,settingsButton);
    [viewBindings enumerateKeysAndObjectsUsingBlock:^(id key, UIView* obj, BOOL *stop) {
        if (obj != view && [obj isKindOfClass:[UIView class]]) {
            obj.translatesAutoresizingMaskIntoConstraints = NO;
        }
    }];
    
    
    // horizontal constraints
    [portraitSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerIndicatorGreenLabel]-timerIndicatorHorizontalGapMetric@timerIndicatorHorizontalGapPriority-[timerIndicatorYellowLabel]-timerIndicatorHorizontalGapMetric@timerIndicatorHorizontalGapPriority-[timerIndicatorRedLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [landscapeSpecificLayoutConstraints addObject:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeLeading multiplier:1 constant:0]];
    [landscapeSpecificLayoutConstraints addObject:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeLeading multiplier:1 constant:0]];

    
    // width of the indicator lights
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    
    [portraitSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timeIntervalView]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [landscapeSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerIndicatorGreenLabel]-separatorHorizontalGapMetric@separatorHorizontalGapPriority-[timeIntervalView]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"[timerProgressView]-[timerProgressStopLabel]" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerProgressView attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:timeIntervalView attribute:NSLayoutAttributeLeading multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerProgressStopLabel attribute:NSLayoutAttributeTrailing relatedBy:NSLayoutRelationEqual toItem:timeIntervalView attribute:NSLayoutAttributeTrailing multiplier:1 constant:0]];
    
    [portraitSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"|[speechTypeSelectionButton]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [landscapeSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerIndicatorGreenLabel]-separatorHorizontalGapMetric@separatorHorizontalGapPriority-[speechTypeSelectionButton]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [portraitSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"[speechHistoryListButton(timerSetupButtonWidthMetric@timerSetupButtonWidthPriority)]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[speechTypeListButton]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[settingsButton]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[flagTriggerButton(timerFlagTriggerButtonWidthMetric)]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[startButton]-0-[stopButton]|" options:0 metrics:layoutMetrics views:viewBindings]];

    [landscapeSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerIndicatorGreenLabel]-separatorHorizontalGapMetric@separatorHorizontalGapPriority-[speechHistoryListButton(timerSetupButtonWidthMetric@timerSetupButtonWidthPriority)]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[speechTypeListButton]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[settingsButton]-separatorHorizontalGapMetric@separatorHorizontalGapPriority-[flagTriggerButton(timerFlagTriggerButtonWidthMetric)]-separatorHorizontalGapMetric@separatorHorizontalGapPriority-[startButton]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[stopButton]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [portraitSpecificLayoutConstraints addObject:[NSLayoutConstraint constraintWithItem:speechHistoryListButton attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeLeading multiplier:1 constant:0]];

    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechTypeListButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:speechHistoryListButton attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:settingsButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:speechHistoryListButton attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];

    
    // vertical constraints
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerProgressStopLabel attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerProgressView attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerProgressStopLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerProgressView attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    
    [portraitSpecificLayoutConstraints addObject:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeTop multiplier:1 constant:0]];
    [portraitSpecificLayoutConstraints addObject:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeTop multiplier:1 constant:0]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    
    [portraitSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-0-[timerIndicatorGreenLabel]-0-[timeIntervalView]-0-[timerProgressView(timerProgressViewHeightMetric)]-separatorVerticalGapMetric@separatorVerticalGapPriority-[speechTypeSelectionButton(speechTypeSelectionButtonHeightMetric@speechTypeSelectionButtonHeightPriority)]-defaultButtonVerticalGapMetric@defaultButtonVerticalGapPriority-[startButton(timerControlButtonHeightMetric@timerControlButtonHeightPriority)]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [landscapeSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-0-[timerIndicatorRedLabel]-timerIndicatorVerticalGapMetric@timerIndicatorVerticalGapPriority-[timerIndicatorYellowLabel]-timerIndicatorVerticalGapMetric@timerIndicatorVerticalGapPriority-[timerIndicatorGreenLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [landscapeSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-0-[timeIntervalView]-0-[timerProgressView(timerProgressViewHeightMetric)]-separatorVerticalGapMetric@separatorVerticalGapPriority-[speechTypeSelectionButton(speechTypeSelectionButtonHeightMetric@speechTypeSelectionButtonHeightPriority)]-separatorVerticalGapMetric@separatorVerticalGapPriority-[startButton(timerControlButtonHeightMetric@timerControlButtonHeightPriority)]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:flagTriggerButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechTypeListButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechHistoryListButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:settingsButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];

    [view addConstraint:[NSLayoutConstraint constraintWithItem:flagTriggerButton attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechTypeListButton attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:speechHistoryListButton attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:settingsButton attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeBottom multiplier:1 constant:0]];

    BOOL isLandscape = [self isLandscape];
    if (!isLandscape) {
        [view addConstraints:portraitSpecificLayoutConstraints];
        self.edgesForExtendedLayout = UIRectEdgeNone;
        [self.tabBarController.tabBar setHidden:NO];
    } else {
        // landscape
        [view addConstraints:landscapeSpecificLayoutConstraints];
        self.edgesForExtendedLayout = UIRectEdgeNone;
        [self.tabBarController.tabBar setHidden:YES];
    }

    if (!isLandscape) {
        [view addConstraints:portraitSpecificLayoutConstraints];
    } else {
        // landscape
        [view addConstraints:landscapeSpecificLayoutConstraints];
    }
    
    if ([params[@"poseForLaunchImage"] boolValue]) {
        timeIntervalView.hidden = YES;
        [startButton setTitle:@"" forState:UIControlStateNormal];
        [stopButton setTitle:@"" forState:UIControlStateNormal];
        [speechTypeSelectionButton setTitle:@"" forState:UIControlStateNormal];
        [speechTypeSelectionButton setTitle:@"" forState:UIControlStateNormal];
        timerProgressStopLabel.text = @"    ";
        timerIndicatorGreenLabel.text = @"";
        timerIndicatorYellowLabel.text = @"";
        timerIndicatorRedLabel.text = @"";
    }
}


-(void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    [[BSAdvertisingManager defaultInstance] setDelegate:self animated:animated];
}


//- (void)willRotateToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration
//{
//    [super willRotateToInterfaceOrientation:toInterfaceOrientation duration:duration];
//    UIInterfaceOrientation currentInterfaceOrientation = self.interfaceOrientation;
//    UIView* view = self.view;
//    if (UIInterfaceOrientationIsPortrait(currentInterfaceOrientation) && UIInterfaceOrientationIsLandscape(toInterfaceOrientation)) {
//        // from portrait to landscape
//        [view removeConstraints:self.portraitSpecificLayoutConstraints];
//        [view addConstraints:self.landscapeSpecificLayoutConstraints];
//    } else if(UIInterfaceOrientationIsLandscape(currentInterfaceOrientation) && UIInterfaceOrientationIsPortrait(toInterfaceOrientation)) {
//        [view removeConstraints:self.landscapeSpecificLayoutConstraints];
//        [view addConstraints:self.portraitSpecificLayoutConstraints];
//    }
//}
//
//- (void)willAnimateRotationToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation duration:(NSTimeInterval)duration
//{
//    [super willAnimateRotationToInterfaceOrientation:interfaceOrientation duration:duration];
//    [self setNeedsStatusBarAppearanceUpdate];
//}
//
//-(void)didRotateFromInterfaceOrientation:(UIInterfaceOrientation)fromInterfaceOrientation
//{
//    [super didRotateFromInterfaceOrientation:fromInterfaceOrientation];
//    UIView* view = self.view;
//    [view setNeedsUpdateConstraints];
//    [view setNeedsLayout];
//}

- (void)viewWillTransitionToSize:(CGSize)size
       withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator
{
    [super viewWillTransitionToSize:size withTransitionCoordinator:coordinator];
    BOOL currentIsLandscape = [self isLandscape];
    BOOL nextIsLandscape = size.width > size.height;
    UIView* view = self.view;
    if (!currentIsLandscape && nextIsLandscape) {
        // from portrait to landscape
        [view removeConstraints:self.portraitSpecificLayoutConstraints];
        [view addConstraints:self.landscapeSpecificLayoutConstraints];
    } else if(currentIsLandscape && !nextIsLandscape) {
        [view removeConstraints:self.landscapeSpecificLayoutConstraints];
        [view addConstraints:self.portraitSpecificLayoutConstraints];
    }
    [view setNeedsUpdateConstraints];
    [view setNeedsLayout];
    [coordinator animateAlongsideTransition:^(id<UIViewControllerTransitionCoordinatorContext>  _Nonnull context) {
        [view layoutIfNeeded];
        [self setNeedsStatusBarAppearanceUpdate];
    } completion:^(id<UIViewControllerTransitionCoordinatorContext>  _Nonnull context) {
    }];
}

#pragma mark Properties



#pragma mark BSAdvertisingManagerDelegate

-(BOOL) advertisingManagerShouldDisplayAd:(BSAdvertisingManager*) mgr
{
    return YES;
}

-(BOOL) advertisingManager:(BSAdvertisingManager*) mgr displayBannerAdView:(UIView*) adView animated:(BOOL) animated

{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    NSDictionary* layoutMetrics = [params layoutMetrics];
    UIView* timeIntervalView = self.timeIntervalView;
    UIView* timerProgressView = self.timerProgressView;
    UIView* view = timeIntervalView.superview;

    CGRect timeIntervalViewFrame = timeIntervalView.frame;
    CGRect timerProgressViewFrame = timerProgressView.frame;
    
    CGRect adViewFinalFrame;
    adViewFinalFrame.size.height = [layoutMetrics[@"adViewHeightMetric"] floatValue];
    adViewFinalFrame.size.width = timeIntervalViewFrame.size.width;
    adViewFinalFrame.origin.x = timeIntervalViewFrame.origin.x;
    adViewFinalFrame.origin.y = timeIntervalViewFrame.origin.y + timeIntervalViewFrame.size.height - adViewFinalFrame.size.height-timerProgressViewFrame.size.height;
    
    [view insertSubview:adView aboveSubview:timeIntervalView];
    void(^positionInitialLocation)() =  ^{
        CGRect adViewInitialFrame = adViewFinalFrame;
        // place off-screen just below the tab bar
        adViewInitialFrame.origin.x = adViewInitialFrame.origin.x + adViewFinalFrame.size.width;
        adView.frame = adViewInitialFrame;
    };
    
    void(^positionFinalLocation)() = ^{
        adView.frame = adViewFinalFrame;
    };
    
    void(^completeSetup)()  = ^{
        adView.translatesAutoresizingMaskIntoConstraints = NO;
        NSMutableArray* layoutConstraints = [NSMutableArray new];
        //NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,adView,timeIntervalView);
        [layoutConstraints addObject:[NSLayoutConstraint constraintWithItem:adView attribute:NSLayoutAttributeLeft relatedBy:NSLayoutRelationEqual toItem:timeIntervalView attribute:NSLayoutAttributeLeft multiplier:1 constant:0]];
        [layoutConstraints addObject:[NSLayoutConstraint constraintWithItem:adView attribute:NSLayoutAttributeRight relatedBy:NSLayoutRelationEqual toItem:timeIntervalView attribute:NSLayoutAttributeRight multiplier:1 constant:0]];
        [layoutConstraints addObject:[NSLayoutConstraint constraintWithItem:adView attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:timerProgressView attribute:NSLayoutAttributeTop multiplier:1 constant:-timerProgressViewFrame.size.height]];
        [layoutConstraints addObject:[NSLayoutConstraint constraintWithItem:adView attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:adViewFinalFrame.size.height]];

        [view addConstraints:layoutConstraints];
        self.adViewLayoutConstraints = layoutConstraints;
    };
    
    if (animated) {
        positionInitialLocation();
        [UIView animateWithDuration:[params[@"adViewAnimationInterval"] doubleValue] animations:^{
            positionFinalLocation();
        } completion:^(BOOL finished) {
            completeSetup();
        }];
    } else {
        positionFinalLocation();
        completeSetup();
    }
    return YES;
}

-(BOOL) advertisingManager:(BSAdvertisingManager*) mgr removeBannerAdView:(UIView*) adView animated:(BOOL) animated
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    UIView* view = adView.superview;
    if (!view) {
        return NO;
    }
    
    CGRect viewBounds = view.bounds;
    CGRect adViewFinalFrame = adView.frame;
    adViewFinalFrame.origin.y = viewBounds.origin.y + viewBounds.size.height;
    
    void(^positionFinalLocation)() = ^{
        adView.frame = adViewFinalFrame;
    };
    
    void(^completeSetup)()  = ^{
        [adView removeFromSuperview];
        self.adViewLayoutConstraints = nil;
    };
    
    NSArray* layoutConstraints = self.adViewLayoutConstraints;
    if (layoutConstraints) {
        [view removeConstraints:layoutConstraints];
    }
    if (animated) {
        [UIView animateWithDuration:[params[@"adViewAnimationInterval"] doubleValue] animations:^{
            positionFinalLocation();
        } completion:^(BOOL finished) {
            completeSetup();
        }];
    } else {
        positionFinalLocation();
        completeSetup();
    }
    return YES;
}


#pragma mark UIPopoverPresentationControllerDelegate


- (void)popoverPresentationControllerDidDismissPopover:(UIPopoverPresentationController *)popoverPresentationController;
{
    if (popoverPresentationController == self.selectSpeechTypePopover) {
        [self updateSpeechTypeSelection];
        self.selectSpeechTypePopover = nil;
    }
}

#pragma mark Action Handlers

-(void) onSpeechHistoryButton:(id) sender
{
    UINavigationController* navCtrl = [[UINavigationController alloc] initWithRootViewController:[self.delegate speechHistoryListViewController]];
    [self presentInPopover:navCtrl fromSender:sender];
}


-(void) onSpeechTypeListButton:(id) sender
{
    UINavigationController* navCtrl = [[UINavigationController alloc] initWithRootViewController:self.delegate.speechConfigViewController];
    [self presentInPopover:navCtrl fromSender:sender];
}

-(void) onSettingsButton:(id) sender
{
    UIViewController* contentCtrl = [self.delegate settingsViewController];
    [self presentInPopover:contentCtrl fromSender:sender];
}


-(void) selectSpeechType:(id) sender
{
    BSSpeechTypeSelectionViewControllerIOS* selectionCtrl = [self newSpeechTypeSelectionViewController];
    [self presentInPopover:selectionCtrl fromSender:sender];
    self.speechTypeSelectionViewController = selectionCtrl;
    self.selectSpeechTypePopover = selectionCtrl.popoverPresentationController;
}



@end
