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
    //UIInterfaceOrientation _lastInterfaceOrientation;
    BOOL _lastOrientationIsLandscape;
}

-(void) layoutForInterfaceIsLandscape:(BOOL) toLandscape fromInterfaceWasLandscape:(UIInterfaceOrientation) currentIsLandscape
{
    UIView* view = self.containerView;
    if (!currentIsLandscape && toLandscape) {
        // from portrait to landscape
        [view removeConstraints:self.portraitSpecificLayoutConstraints];
        [view addConstraints:self.landscapeSpecificLayoutConstraints];
        self.edgesForExtendedLayout = UIRectEdgeAll;
        [self.tabBarController.tabBar setHidden:YES];
    } else if(currentIsLandscape && !toLandscape) {
        [view removeConstraints:self.landscapeSpecificLayoutConstraints];
        [view addConstraints:self.portraitSpecificLayoutConstraints];
        self.edgesForExtendedLayout = UIRectEdgeNone;
        [self.tabBarController.tabBar setHidden:NO];
    }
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
    NSDictionary* layoutMetrics = [params layoutMetrics];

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
    
    [timeIntervalView setContentCompressionResistancePriority:UILayoutPriorityFittingSizeLevel forAxis:UILayoutConstraintAxisVertical];
    // horizontal constraints
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerIndicatorGreenLabel]-timerIndicatorHorizontalGapMetric@timerIndicatorHorizontalGapPriority-[timerIndicatorYellowLabel]-timerIndicatorHorizontalGapMetric@timerIndicatorHorizontalGapPriority-[timerIndicatorRedLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    // width of the indicator lights
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    
    
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timeIntervalView]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerProgressView]-[timerProgressStopLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[flagTriggerButton(timerFlagTriggerButtonWidthMetric@750)]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[speechTypeSelectionButton]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[startButton]-defaultButtonHorizontalGapMetric@defaultButtonHorizontalGapPriority-[stopButton]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    
    
    // vertical constraints
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerProgressView attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:timerProgressStopLabel attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerProgressStopLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerProgressView attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];


    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeTop multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeTop multiplier:1 constant:0]];


    [portraitSpecificLayoutConstraints addObject:[NSLayoutConstraint constraintWithItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    
    
    [portraitSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-0-[timerIndicatorGreenLabel]-0-[timeIntervalView]-[timerProgressStopLabel(>=timerProgressViewHeightMetric)]-defaultVerticalGapMetric@defaultVerticalGapPriority-[speechTypeSelectionButton(speechTypeSelectionButtonHeightMetric@speechTypeSelectionButtonHeightPriority)]-defaultButtonVerticalGapMetric@defaultButtonVerticalGapPriority-[startButton(timerControlButtonHeightMetric@timerControlButtonHeightPriority)]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [landscapeSpecificLayoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|-0-[timerIndicatorGreenLabel(timerIndicatorLandscapeHeightMetric@timerIndicatorLandscapeHeightPriority)]-0-[timeIntervalView]-0-[timerProgressStopLabel(>=timerProgressViewHeightMetric)]-defaultVerticalGapMetric@defaultVerticalGapPriority-[speechTypeSelectionButton(0)]-0-[startButton(0)]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:stopButton attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:startButton attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];

    [view addConstraint:[NSLayoutConstraint constraintWithItem:flagTriggerButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:speechTypeSelectionButton attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:flagTriggerButton attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:speechTypeSelectionButton attribute:NSLayoutAttributeCenterY multiplier:1 constant:0]];
    
    UIInterfaceOrientation interfaceOrientation = [UIApplication sharedApplication].statusBarOrientation;
    if (UIInterfaceOrientationIsPortrait(interfaceOrientation)) {
        [view addConstraints:portraitSpecificLayoutConstraints];
        self.edgesForExtendedLayout = UIRectEdgeNone;
        [self.tabBarController.tabBar setHidden:NO];
    } else {
        // landscape
        [view addConstraints:landscapeSpecificLayoutConstraints];
        self.edgesForExtendedLayout = UIRectEdgeNone;
        [self.tabBarController.tabBar setHidden:YES];
    }
    _lastOrientationIsLandscape = [self isLandscape];
    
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
        
        [flagTriggerButton setTitle:@"" forState:UIControlStateNormal];
    }
}


-(void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    BOOL isLandscape = [self isLandscape];
    if (isLandscape != _lastOrientationIsLandscape) {
        [self setupControlsForInterfaceIsLandscape:isLandscape];
        [self layoutForInterfaceIsLandscape:isLandscape fromInterfaceWasLandscape:_lastOrientationIsLandscape];
    }
    _lastOrientationIsLandscape = isLandscape;
    
    [[BSAdvertisingManager defaultInstance] setDelegate:self animated:animated];
}


- (void)viewWillTransitionToSize:(CGSize)size
       withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator
{
    [super viewWillTransitionToSize:size withTransitionCoordinator:coordinator];
    BOOL isLandscape = size.width > size.height;
    [self layoutForInterfaceIsLandscape:isLandscape fromInterfaceWasLandscape:_lastOrientationIsLandscape];
    [coordinator animateAlongsideTransition:^(id<UIViewControllerTransitionCoordinatorContext>  _Nonnull context) {
        [self setNeedsStatusBarAppearanceUpdate];
        [self setupControlsForInterfaceIsLandscape:isLandscape];
        [self.view layoutIfNeeded];
        [self.view setNeedsDisplay];
    } completion:^(id<UIViewControllerTransitionCoordinatorContext>  _Nonnull context) {
        self->_lastOrientationIsLandscape = [self isLandscape];
    }];
}


-(BOOL)prefersStatusBarHidden
{
    return [self isLandscape];
}

#pragma mark BSAdvertisingManagerDelegate

-(BOOL) advertisingManagerShouldDisplayAd:(BSAdvertisingManager*) mgr
{
    return self.speechTimerLogic.timerStarted;
}

-(BOOL) advertisingManager:(BSAdvertisingManager*) mgr displayBannerAdView:(UIView*) adView animated:(BOOL) animated

{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    NSDictionary* layoutMetrics = [params layoutMetrics];
    UITabBarController* tabBarController = self.tabBarController;
    UIView* view = tabBarController.view;
    adView.translatesAutoresizingMaskIntoConstraints = NO;

    CGFloat adViewHeightMetric = [layoutMetrics[@"adViewHeightMetric"] floatValue];

    [view addSubview:adView];
    
    NSMutableArray* layoutConstraints = [NSMutableArray new];
    NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,adView);
    [layoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|[adView]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [layoutConstraints addObject:[NSLayoutConstraint constraintWithItem:adView attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:adViewHeightMetric]];
    NSLayoutConstraint* adViewBottomConstraint = [NSLayoutConstraint constraintWithItem:adView attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeBottom multiplier:1 constant:0];
    [layoutConstraints addObject:adViewBottomConstraint];
    [view addConstraints:layoutConstraints];
    
    self.adViewLayoutConstraints = layoutConstraints;
    self.adViewBottomConstraint = adViewBottomConstraint;

    void(^positionInitialLocation)(void) =  ^{
        // place off-screen just below the tab bar
        adViewBottomConstraint.constant = adViewHeightMetric;
        [view layoutIfNeeded];
    };
    
    void(^positionFinalLocation)(void) = ^{
        //adView.frame = adViewFinalFrame;
        adViewBottomConstraint.constant = 0;
        [view layoutIfNeeded];
    };
    
    void(^completeSetup)(BOOL)  = ^(BOOL animationFinished){
        // nothing here
    };
    
    if (animated) {
        positionInitialLocation();
        [UIView animateWithDuration:[params[@"adViewAnimationInterval"] doubleValue] animations:positionFinalLocation completion:completeSetup];
    } else {
        positionFinalLocation();
        completeSetup(YES);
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
    
    void(^positionFinalLocation)(void) = ^{
        //adView.frame = adViewFinalFrame;
        self.adViewBottomConstraint.constant = adViewFinalFrame.size.height;
        [view layoutIfNeeded];
    };
    
    void(^completeSetup)(void)  = ^{
        NSArray* layoutConstraints = self.adViewLayoutConstraints;
        if (layoutConstraints) {
            [view removeConstraints:layoutConstraints];
            self.adViewLayoutConstraints = nil;
        }
        [adView removeFromSuperview];
    };
    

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

@end
