//
//  BSSpeechTimerViewController_Phone.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 29-06-13.
//
//
#import <iAd/iAd.h>
#import "FoundationAdditions.h"
#import "UIExtras.h"
#import "BSUserInterfaceDefaults.h"
#import "BSTimeIntervalView.h"
#import "BSSpeechTimerViewControllerIOS_Private.h"
#import "BSSpeechTimerViewController_Phone.h"
#import "BSSpeechConfigLogic.h"
#import "BSSpeechTimerLogic.h"

@interface BSSpeechTimerViewController_Phone ()

@property (nonatomic,strong) NSArray* portraitSpecificLayoutConstraints;
@property (nonatomic,strong) NSArray* landscapeSpecificLayoutConstraints;

@property (nonatomic,strong) NSArray* adViewLayoutConstraints;
@property (nonatomic,weak) NSLayoutConstraint* adViewBottomConstraint;

@end


@implementation BSSpeechTimerViewController_Phone {
    
}

-(void) setupControlsForInterfaceIsLandscape:(BOOL) interfaceIsLandscape
{
    if (interfaceIsLandscape) {
        self.startButton.alpha = 0;
        self.stopButton.alpha = 0;
        self.speechTypeSelectionButton.alpha = 0;
        self.flagTriggerButton.alpha = 0;
    } else {
        self.startButton.alpha = 1;
        self.stopButton.alpha = 1;
        self.speechTypeSelectionButton.alpha = 1;
        self.flagTriggerButton.alpha = 1;
    }
}

#pragma mark BSSpeechTimerViewControllerIOS

-(void) greenButtonPressed:(id) sender
{
    [super greenButtonPressed:sender];
    // there's no need to do a feature check since the advertising manager will not display ads if not running (hence feature check was done to start the advertising manager).
    [[BSAdvertisingManager defaultInstance] showAdvertisement:YES animated:YES];
}


-(void) redButtonPressed:(id) sender
{
    [super redButtonPressed:sender];
    BSAdvertisingManager* adMgr = [BSAdvertisingManager defaultInstance];
    if(adMgr.delegate == self) {
        [adMgr showAdvertisement:NO animated:YES];
    }
}

#pragma mark UIViewController

-(void)loadView
{
    [super loadView];
    
    UIView* view = self.containerView;

    BSTimeIntervalView* timerIndicatorGreenLabel = self.timerIndicatorGreenLabel;
    BSTimeIntervalView* timerIndicatorYellowLabel = self.timerIndicatorYellowLabel;
    BSTimeIntervalView* timerIndicatorRedLabel = self.timerIndicatorRedLabel;
    BSTimeIntervalView* timeIntervalView = self.timeIntervalView;
    UIProgressView* timerProgressView = self.timerProgressView;
    BSTimeIntervalView* timerProgressStopLabel = self.timerProgressStopLabel;
    UIButton* speechTypeSelectionButton = self.speechTypeSelectionButton;
    UIButton* startButton = self.startButton;
    UIButton* stopButton = self.stopButton;
    UIButton* flagTriggerButton = self.flagTriggerButton;
    
    const CGSize speechTypeSelectionButtonSize = [self calculateMinimumButtonSizeForLabel:self.speechTypeSelectionButtonTitle];
    
    
    [view addSubview:timerIndicatorGreenLabel];
    [view addSubview:timerIndicatorYellowLabel];
    [view addSubview:timerIndicatorRedLabel];

    // The TV-Out view controller doesn't have these subviews.
    [view addSubview:timerProgressView];
    [view addSubview:timerProgressStopLabel];
    [view addSubview:speechTypeSelectionButton];
    [view addSubview:startButton];
    [view addSubview:stopButton];
    [view addSubview:flagTriggerButton];

    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    NSMutableDictionary* layoutMetrics = [[params layoutMetrics] mutableCopy];
    
    layoutMetrics[@"speechTypeSelectionButtonHeightMetric"] = @(speechTypeSelectionButtonSize.height);

    NSMutableArray* portraitSpecificLayoutConstraints = [NSMutableArray new];
    NSMutableArray* landscapeSpecificLayoutConstraints = [NSMutableArray new];
    self.portraitSpecificLayoutConstraints = portraitSpecificLayoutConstraints;
    self.landscapeSpecificLayoutConstraints = landscapeSpecificLayoutConstraints;
    
    NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,timerIndicatorGreenLabel,timerIndicatorYellowLabel,timerIndicatorRedLabel,timeIntervalView,timerProgressView,timerProgressStopLabel,speechTypeSelectionButton,startButton,stopButton,flagTriggerButton);
    [viewBindings enumerateKeysAndObjectsUsingBlock:^(id key, UIView* obj, BOOL *stop) {
        if (obj != view && [obj isKindOfClass:[UIView class]]) {
            obj.translatesAutoresizingMaskIntoConstraints = NO;
        }
    }];
    const CGSize flagTriggerButtonSize = [self calculateMinimumButtonSizeForLabel:self.flagTriggerButtonTitle];
    
    const CGSize timerControlSize = [self calculateMinimumTimerControlSizeForButton:stopButton];
    layoutMetrics[@"timerControlButtonHeightMetric"] = @(timerControlSize.height);
    layoutMetrics[@"timerFlagTriggerButtonWidthMetric"] = @(flagTriggerButtonSize.width);

    // ---
    // horizontal constraints
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerIndicatorGreenLabel]-timerIndicatorHorizontalGapMetric@timerIndicatorHorizontalGapPriority-[timerIndicatorYellowLabel]-timerIndicatorHorizontalGapMetric@timerIndicatorHorizontalGapPriority-[timerIndicatorRedLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    // width of the indicator lights
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    
    
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timeIntervalView]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerProgressView]-[timerProgressStopLabel(>=timerProgressStopLabelMinWidthMetric@timerProgressStopLabelMinWidthPriority)]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[flagTriggerButton(timerFlagTriggerButtonWidthMetric@50)]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[speechTypeSelectionButton]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[startButton]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[stopButton]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];

    [speechTypeSelectionButton setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisHorizontal];
    
    [timeIntervalView setContentHuggingPriority:UILayoutPriorityFittingSizeLevel-10 forAxis:UILayoutConstraintAxisHorizontal];

    [stopButton setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisHorizontal];
    [startButton setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisHorizontal];

    // ---
    // vertical constraints
    [timeIntervalView setContentCompressionResistancePriority:UILayoutPriorityFittingSizeLevel forAxis:UILayoutConstraintAxisVertical];

    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerProgressView attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerProgressStopLabel attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerProgressStopLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:timerProgressView attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];


    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeTop multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeTop multiplier:1 constant:0]];

    NSLayoutConstraint* portraitSquareLabel = [NSLayoutConstraint constraintWithItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0];
    portraitSquareLabel.priority = UILayoutPriorityDefaultHigh;

    [portraitSpecificLayoutConstraints addObject:portraitSquareLabel];
    
    NSLayoutConstraint* topConstraint;
    if(@available(iOS 11.0,* )) {
        UILayoutGuide* layoutGuide = view.safeAreaLayoutGuide;
        topConstraint = [NSLayoutConstraint constraintWithItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:layoutGuide attribute:NSLayoutAttributeTop multiplier:1 constant:0];
    } else {
        // There isn't any way to offset the timer lights to be below the status bar.
        // `topLayoutGuide` can't be a layout constraint since `view` is a container view and not the root view controller's view.
        // Furthermore `[topLayoutGuide length]` keep returning zero, thus can't really find the offset
        // So for iOS 10, just leave the lights to be under the time indicator
        topConstraint = [NSLayoutConstraint constraintWithItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeTop multiplier:1 constant:0];
    }
    [portraitSpecificLayoutConstraints addObject:topConstraint];

    [portraitSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"V:[timerIndicatorGreenLabel]-0-[timeIntervalView]-[timerProgressStopLabel(>=timerProgressViewHeightMetric)]-defaultVerticalGapMetric@defaultVerticalGapPriority-[speechTypeSelectionButton(>=speechTypeSelectionButtonHeightMetric@speechTypeSelectionButtonHeightPriority)]-defaultButtonVerticalGapMetric@defaultButtonVerticalGapPriority-[startButton(>=timerControlButtonHeightMetric@timerControlButtonHeightPriority)]|" options:0 metrics:layoutMetrics views:viewBindings]];
        
    [landscapeSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-0-[timerIndicatorGreenLabel(timerIndicatorLandscapeHeightMetric@timerIndicatorLandscapeHeightPriority)]-0-[timeIntervalView]-0-[timerProgressStopLabel(>=timerProgressViewHeightMetric)]-defaultVerticalGapMetric@defaultVerticalGapPriority-[speechTypeSelectionButton(0)]-0-[startButton(0)]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];

    [view addConstraint:[NSLayoutConstraint constraintWithItem:flagTriggerButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:speechTypeSelectionButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:flagTriggerButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationGreaterThanOrEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:flagTriggerButtonSize.height]];

    [view addConstraint:[NSLayoutConstraint constraintWithItem:flagTriggerButton attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:speechTypeSelectionButton attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
    
    [stopButton setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisVertical];
    [startButton setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisVertical];
    
    [speechTypeSelectionButton setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisVertical];

    [timeIntervalView setContentHuggingPriority:UILayoutPriorityFittingSizeLevel-10 forAxis:UILayoutConstraintAxisVertical];

    // Setup portrait / landscape
    
    [view addConstraints:portraitSpecificLayoutConstraints];
    [view addConstraints:landscapeSpecificLayoutConstraints];
    [NSLayoutConstraint deactivateConstraints:landscapeSpecificLayoutConstraints];

    // Layout Ends
    
    self.edgesForExtendedLayout = UIRectEdgeNone;
    
    if ([params[@"poseForLaunchImage"] boolValue]) {
        timeIntervalView.hidden = YES;
        [startButton setTitle:@"" forState:UIControlStateNormal];
        [stopButton setTitle:@"" forState:UIControlStateNormal];
        [speechTypeSelectionButton setTitle:@"" forState:UIControlStateNormal];
        [speechTypeSelectionButton setTitle:@"" forState:UIControlStateNormal];
        //timerProgressStopLabel.text = @"    ";
//        timerIndicatorGreenLabel.text = @"";
//        timerIndicatorYellowLabel.text = @"";
//        timerIndicatorRedLabel.text = @"";
        
        [flagTriggerButton setTitle:@"" forState:UIControlStateNormal];
    }
    [view setNeedsUpdateConstraints];
}


-(void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    
    UIView* view = self.containerView;
    CGRect viewBounds = view.bounds;
    BOOL isLandscape = viewBounds.size.width > viewBounds.size.height;
    [self setupControlsForInterfaceIsLandscape:isLandscape];

    [[BSAdvertisingManager defaultInstance] setDelegate:self animated:animated];
}


- (void)viewWillTransitionToSize:(CGSize)size
       withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator
{
    [super viewWillTransitionToSize:size withTransitionCoordinator:coordinator];
    BOOL nextIsLandscape = size.width > size.height;
    [self.tabBarController.tabBar setHidden:nextIsLandscape];
    [coordinator animateAlongsideTransition:^(id<UIViewControllerTransitionCoordinatorContext>  _Nonnull context) {
        [self.view setNeedsUpdateConstraints];
        [self setNeedsStatusBarAppearanceUpdate];
        [self setupControlsForInterfaceIsLandscape:nextIsLandscape];
        [self.view layoutIfNeeded];
    } completion:^(id<UIViewControllerTransitionCoordinatorContext>  _Nonnull context) {
    }];
}

-(void) updateViewConstraints
{
    [super updateViewConstraints];
    UIView* view = self.containerView;
    CGRect viewBounds = view.bounds;
    BOOL isLandscape = viewBounds.size.width > viewBounds.size.height;
    if (isLandscape) {
        [NSLayoutConstraint activateConstraints:self.landscapeSpecificLayoutConstraints];
        [NSLayoutConstraint deactivateConstraints:self.portraitSpecificLayoutConstraints];
    } else {
        [NSLayoutConstraint activateConstraints:self.portraitSpecificLayoutConstraints];
        [NSLayoutConstraint deactivateConstraints:self.landscapeSpecificLayoutConstraints];
    }
}


-(BOOL)prefersStatusBarHidden
{
    return [self isLandscape];
}

#pragma mark BSAdvertisingManagerDelegate

-(BOOL) advertisingManagerShouldDisplayAd:(BSAdvertisingManager*) mgr
{
    //return self.speechTimerLogic.timerStarted;
    return NO;
}

-(BOOL) advertisingManager:(BSAdvertisingManager*) mgr displayBannerAdView:(UIView*) adView animated:(BOOL) animated
{
    if(!adView) {
        DDLogDebug(@"Will not display a nil ad view");
        return NO;
    }

//    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
//    NSDictionary* layoutMetrics = [params layoutMetrics];
//    UITabBarController* tabBarController = self.tabBarController;
//    UIView* view = tabBarController.view;
//    adView.translatesAutoresizingMaskIntoConstraints = NO;
//
//    CGFloat adViewHeightMetric = [layoutMetrics[@"adViewHeightMetric"] floatValue];
//
//    [view addSubview:adView];
//
//    NSMutableArray* layoutConstraints = [NSMutableArray new];
//    NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,adView);
//    [layoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|[adView]|" options:0 metrics:layoutMetrics views:viewBindings]];
//    [layoutConstraints addObject:[NSLayoutConstraint constraintWithItem:adView attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:adViewHeightMetric]];
//    NSLayoutConstraint* adViewBottomConstraint = [NSLayoutConstraint constraintWithItem:adView attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeBottom multiplier:1 constant:0];
//    [layoutConstraints addObject:adViewBottomConstraint];
//    [view addConstraints:layoutConstraints];
//
//    self.adViewLayoutConstraints = layoutConstraints;
//    self.adViewBottomConstraint = adViewBottomConstraint;
//
//    void(^positionInitialLocation)(void) =  ^{
//        // place off-screen just below the tab bar
//        adViewBottomConstraint.constant = adViewHeightMetric;
//        [view layoutIfNeeded];
//    };
//
//    void(^positionFinalLocation)(void) = ^{
//        //adView.frame = adViewFinalFrame;
//        adViewBottomConstraint.constant = 0;
//        [view layoutIfNeeded];
//    };
//
//    void(^completeSetup)(BOOL)  = ^(BOOL animationFinished){
//        // nothing here
//    };
//
//    if (animated) {
//        positionInitialLocation();
//        [UIView animateWithDuration:[params[@"adViewAnimationInterval"] doubleValue] animations:positionFinalLocation completion:completeSetup];
//    } else {
//        positionFinalLocation();
//        completeSetup(YES);
//    }
    return YES;
}

-(BOOL) advertisingManager:(BSAdvertisingManager*) mgr removeBannerAdView:(UIView*) adView animated:(BOOL) animated
{
//    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
//    UIView* view = adView.superview;
//    if (!view) {
//        return NO;
//    }
//
//    CGRect viewBounds = view.bounds;
//    CGRect adViewFinalFrame = adView.frame;
//    adViewFinalFrame.origin.y = viewBounds.origin.y + viewBounds.size.height;
//
//    void(^positionFinalLocation)(void) = ^{
//        //adView.frame = adViewFinalFrame;
//        self.adViewBottomConstraint.constant = adViewFinalFrame.size.height;
//        [view layoutIfNeeded];
//    };
//
//    void(^completeSetup)(void)  = ^{
//        NSArray* layoutConstraints = self.adViewLayoutConstraints;
//        if (layoutConstraints) {
//            [view removeConstraints:layoutConstraints];
//            self.adViewLayoutConstraints = nil;
//        }
//        [adView removeFromSuperview];
//    };
//
//
//    if (animated) {
//        [UIView animateWithDuration:[params[@"adViewAnimationInterval"] doubleValue] animations:^{
//            positionFinalLocation();
//        } completion:^(BOOL finished) {
//            completeSetup();
//        }];
//    } else {
//        positionFinalLocation();
//        completeSetup();
//    }
    return YES;
}

@end
