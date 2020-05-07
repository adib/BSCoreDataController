//
//  BSSpeechTimerViewController_Ext.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 29-07-13.
//
//
#import "FoundationAdditions.h"

#import "BSUserInterfaceDefaults.h"

#import "BSTimeIntervalView.h"
#import "BSSpeechTimerViewController_Ext.h"
#import "BSSpeechTimerViewControllerIOS_Private.h"

#import "BSSpeechTimerPresenter.h"

@interface BSSpeechTimerViewController_Ext ()

@end

@implementation BSSpeechTimerViewController_Ext

-(CGFloat) initialTopLayoutConstraintHeight
{
    return 0;
}

#pragma mark Notification Handlers

//-(void) updateButtonTexts:(NSNotification*) notification
//{
//    [super updateButtonTexts:notification];
//    [self updateTimerLightsText:notification];
//    //BSSpeechTimerLogic* logic = self.speechTimerLogic;
//    if (notification && notification.object != logic) {
//        return;
//    }
//
////    BSSpeechLog* speechLog = logic.speechLog;
////    self.speechTypeLabel.text = speechLog.speechTypeName;
////    self.oratorNameLabel.text = speechLog.oratorName;
//}

//-(void) updateTimerLightsText:(NSNotification*) notification
//{
//    DDLogDebug(@"green label before: %@",self.timerIndicatorGreenLabel.text);
//    //[super updateTimerLightsText:notification];
//    DDLogDebug(@"green label after: %@",self.timerIndicatorGreenLabel.text);
//}


-(void) speechTimerDidActivate:(NSNotification*) notification
{
    BSSpeechTimerPresenter* activatedPresenter = notification.object;
    if (![activatedPresenter isKindOfClass:[BSSpeechTimerPresenter class]]) {
        return;
    }
    if (activatedPresenter == self.presenter) {
        return;
    }
    // we don't need a router for the presenter
    BSSpeechTimerPresenter* newPresenter = [activatedPresenter copyWithRouter:nil];
    self.presenter = newPresenter;
    [newPresenter refreshPresentation];
}

#pragma mark Factories


//-(UILabel*) newTimerIndicatorLabel
//{
//    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
//    UILabel* label = [UILabel new];
//    label.layer.cornerRadius = [params[@"timerIndicatorRoundedRectRadius"] floatValue];
//    label.textAlignment = NSTextAlignmentCenter;
//    label.numberOfLines = 1;
//    label.adjustsFontSizeToFitWidth = YES;
//    label.minimumScaleFactor = 0.25;
//    label.font = [[UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline] fontWithSize:[params[@"timerIndicatorExternalDisplayFontHeight"] floatValue]];
//    return label;
//}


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
    BSTimeIntervalView* timerIndicatorGreenLabel = self.timerIndicatorGreenLabel;
    BSTimeIntervalView* timerIndicatorYellowLabel = self.timerIndicatorYellowLabel;
    BSTimeIntervalView* timerIndicatorRedLabel = self.timerIndicatorRedLabel;
    UILabel* oratorNameLabel = self.oratorNameLabel;
    UILabel* speechTypeLabel = self.speechTypeLabel;
    BSTimeIntervalView* timeIntervalView = self.timeIntervalView;

    [view addSubview:oratorNameLabel];
    [view addSubview:speechTypeLabel];
    
    [view addSubview:timerIndicatorGreenLabel];
    [view addSubview:timerIndicatorYellowLabel];
    [view addSubview:timerIndicatorRedLabel];
    
    NSDictionary* viewBindings = NSDictionaryOfVariableBindings(timerIndicatorGreenLabel,timerIndicatorYellowLabel,timerIndicatorRedLabel,timeIntervalView,oratorNameLabel,speechTypeLabel);
    [viewBindings enumerateKeysAndObjectsUsingBlock:^(id key, UIView* obj, BOOL *stop) {
        if ([obj isKindOfClass:[UIView class]]) {
            obj.translatesAutoresizingMaskIntoConstraints = NO;
        }
    }];
    NSDictionary* layoutMetrics = [params layoutMetrics];

    
    // horizontal layout
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timerIndicatorGreenLabel]-timerIndicatorHorizontalGapMetric@timerIndicatorHorizontalGapPriority-[timerIndicatorYellowLabel]-timerIndicatorHorizontalGapMetric@timerIndicatorHorizontalGapPriority-[timerIndicatorRedLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    // width of the indicator lights
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeWidth multiplier:1 constant:0]];

    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[timeIntervalView]|" options:0 metrics:layoutMetrics views:viewBindings]];
    
    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[speechTypeLabel]-[oratorNameLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];

    // vertical layout
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeHeight multiplier:[params[@"timerIndicatorExternalDisplayHeightRatio"] floatValue] constant:0]];

    
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorYellowLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeTop multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:timerIndicatorRedLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:timerIndicatorGreenLabel attribute:NSLayoutAttributeTop multiplier:1 constant:0]];

    //[view addConstraint:[NSLayoutConstraint constraintWithItem:oratorNameLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:speechTypeLabel attribute:NSLayoutAttributeHeight multiplier:1 constant:0]];
    [view addConstraint:[NSLayoutConstraint constraintWithItem:oratorNameLabel attribute:NSLayoutAttributeBaseline relatedBy:NSLayoutRelationEqual toItem:speechTypeLabel attribute:NSLayoutAttributeBaseline multiplier:1 constant:0]];
    [oratorNameLabel setContentHuggingPriority:UILayoutPriorityDefaultHigh - 50 forAxis:UILayoutConstraintAxisVertical];
    [speechTypeLabel setContentHuggingPriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisVertical];
    [timeIntervalView setContentHuggingPriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisVertical];

    [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[timerIndicatorGreenLabel]-0-[timeIntervalView]-0-[speechTypeLabel]|" options:0 metrics:layoutMetrics views:viewBindings]];

}

- (void)viewDidLoad
{
    [super viewDidLoad];
	// Do any additional setup after loading the view.
    
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(speechTimerDidActivate:) name:BSSpeechTimerDidActivateNotification object:nil];
}

-(void)viewWillLayoutSubviews
{
    [super viewWillLayoutSubviews];
    CGRect bounds = self.view.bounds;
    CGFloat titleFontHeight = ceilf(bounds.size.height / 24) * 2;
    self.oratorNameLabel.font = [[UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline] fontWithSize:titleFontHeight];
    self.speechTypeLabel.font = [[UIFont preferredFontForTextStyle:UIFontTextStyleHeadline] fontWithSize:titleFontHeight];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}


-(void)encodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super encodeRestorableStateWithCoder:coder];
    /*
    if (_oratorNameLabel) {
        [coder encodeObject:_oratorNameLabel.text forKey:@"oratorNameLabelText"];
    }
    if (_speechTypeLabel) {
        [coder encodeObject:_speechTypeLabel.text forKey:@"speechTypeLabelText"];
    }
     */
}


-(void)decodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super decodeRestorableStateWithCoder:coder];
    /*
    if (_oratorNameLabel) {
        _oratorNameLabel.text = [coder decodeObjectForKey:@"oratorNameLabelText"];
    }
    if (_speechTypeLabel) {
        _speechTypeLabel.text = [coder decodeObjectForKey:@"speechTypeLabelText"];
    }
     */
}

#pragma mark Property Access

-(UILabel *)oratorNameLabel
{
    if (!_oratorNameLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

        _oratorNameLabel = [UILabel new];
        _oratorNameLabel.numberOfLines = 1;
        _oratorNameLabel.adjustsFontSizeToFitWidth = YES;
        _oratorNameLabel.baselineAdjustment = UIBaselineAdjustmentAlignBaselines;
        //_oratorNameLabel.font = [[UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline] fontWithSize:[params[@"defaultExternalDisplayFontHeight"] floatValue]];
        //_oratorNameLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline];

        _oratorNameLabel.textAlignment = NSTextAlignmentRight;
        _oratorNameLabel.lineBreakMode = NSLineBreakByTruncatingMiddle;
    }
    return _oratorNameLabel;
}

-(UILabel *)speechTypeLabel
{
    if (!_speechTypeLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];

        _speechTypeLabel = [UILabel new];
        _speechTypeLabel.numberOfLines = 1;
        _speechTypeLabel.adjustsFontSizeToFitWidth = YES;
        _speechTypeLabel.baselineAdjustment = UIBaselineAdjustmentAlignBaselines;
//        _speechTypeLabel.font = [[UIFont preferredFontForTextStyle:UIFontTextStyleHeadline] fontWithSize:[params[@"defaultExternalDisplayFontHeight"] floatValue]];
        //_speechTypeLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];

        _speechTypeLabel.textAlignment = NSTextAlignmentLeft;
        _speechTypeLabel.lineBreakMode = NSLineBreakByTruncatingMiddle;
    }
    return _speechTypeLabel;
}

// MARK: - BSSpeechTimerPresenterOutput

-(void) updateSpeechTypeName:(NSString*) speechTypeName oratorName:(NSString*) oratorName;
{
    self.speechTypeLabel.text = speechTypeName;
    self.oratorNameLabel.text = oratorName;
    [self.view setNeedsLayout];
}
@end
