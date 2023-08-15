//
//  BSBannerHostingTableViewController.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 04-01-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//

#import "BSBannerHostingTableViewController.h"
#import "BSUserInterfaceDefaults.h"



@interface BSBannerHostingTableViewController ()

@property (nonatomic,strong) NSArray* bannerModeLayoutConstraints;
@property (nonatomic,weak) NSLayoutConstraint* adViewBottomConstraint;
//@property (nonatomic) UIEdgeInsets normalTableViewInset;
@property (nonatomic,weak) UIView* adView;
@end

@implementation BSBannerHostingTableViewController {
    UITableViewStyle _tableViewStyle;
}

- (id)initWithStyle:(UITableViewStyle)style
{
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _tableViewStyle = style;
    }
    return self;
}

-(void)loadView
{
    CGRect rect = CGRectMake(0, 0, 320, 320); // dummy initial rect
    UIView* view = [[UIView alloc] initWithFrame:rect];
    view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    view.translatesAutoresizingMaskIntoConstraints = YES;
    UITableView* tableView = self.tableView;
    tableView.frame = rect;
    [view addSubview:tableView];
    
    NSMutableArray* layoutConstraints = [NSMutableArray new];
    NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,tableView);
    [layoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|[tableView]|" options:0 metrics:nil views:viewBindings]];
    [layoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[tableView]|" options:0 metrics:nil views:viewBindings]];
    [view addConstraints:layoutConstraints];
    self.view = view;
}

- (void)viewWillTransitionToSize:(CGSize)size
       withTransitionCoordinator:(id<UIViewControllerTransitionCoordinator>)coordinator;
{
    [super viewWillTransitionToSize:size withTransitionCoordinator:coordinator];
    const BOOL isLandscape = size.width > size.height;
    UIView* adView = self.adView;
    if (adView) {
        CGRect adViewFrame = adView.frame;
        NSLayoutConstraint* adViewBottomConstraint = self.adViewBottomConstraint;
        if (isLandscape) {
            // apparently when landscape the iAd view halved itself and leave an empty hole.
            adViewBottomConstraint.constant = ceilf(adViewFrame.size.height / 2);
        } else {
            adViewBottomConstraint.constant = 0;
        }
        [adView.superview layoutIfNeeded];
    }
}



#pragma mark Property Access

@synthesize tableView = _tableView;

-(UITableView *)tableView
{
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:_tableViewStyle];
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.translatesAutoresizingMaskIntoConstraints = NO;
    }
    return _tableView;
}

#pragma mark UITableViewDataSource

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return 0;
}

#pragma mark UITableViewDelegate

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return nil;
}

#pragma mark BSAdvertisingManagerDelegate


-(BOOL) advertisingManager:(BSAdvertisingManager*) mgr displayBannerAdView:(UIView*) adView animated:(BOOL) animated
{
    if(!adView) {
        DDLogDebug(@"Will not display a nil ad view");
        return NO;
    }
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    NSDictionary* layoutMetrics = [params layoutMetrics];
    CGFloat adViewHeightMetric = [layoutMetrics[@"adViewHeightMetric"] floatValue];
    
    UITableView* tableView = self.tableView;
    UIView* view = self.view;
    UILayoutGuide* const safeAreaLayoutGuide = view.safeAreaLayoutGuide;
    NSLayoutYAxisAnchor* const viewBottomAnchor = safeAreaLayoutGuide.bottomAnchor;

    [view insertSubview:adView aboveSubview:tableView];
    
    adView.translatesAutoresizingMaskIntoConstraints = NO;
    NSMutableArray* layoutConstraints = [NSMutableArray new];
    NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,adView,tableView);
    [layoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|[adView]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [layoutConstraints addObject:[NSLayoutConstraint constraintWithItem:adView attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:adViewHeightMetric]];
    NSLayoutConstraint* adViewBottomConstraint = [viewBottomAnchor constraintEqualToSystemSpacingBelowAnchor:adView.bottomAnchor multiplier:1];
    adViewBottomConstraint.active = YES;
    [layoutConstraints addObject:adViewBottomConstraint];
    [view addConstraints:layoutConstraints];
    self.bannerModeLayoutConstraints = layoutConstraints;
    self.adViewBottomConstraint = adViewBottomConstraint;

    DDLogDebug(@"Added constraints: %@",layoutConstraints);
    
    void(^positionInitialLocation)(void) =  ^{
        // BEFORE iOS 11: bottomLayoutGuide.length
        // SINCE iOS 11: view.safeAreaInsets.bottom
        // https://stackoverflow.com/a/57878897/199360
        const UIEdgeInsets viewSafeAreaInsets = view.safeAreaInsets;
        adViewBottomConstraint.constant = viewSafeAreaInsets.bottom;
        [view layoutIfNeeded];
    };
    
    void(^positionFinalLocation)(void) = ^{
        adViewBottomConstraint.constant = 0;
        [view layoutIfNeeded];
    };
    
    void(^completeSetup)(BOOL)  = ^(BOOL finished){
        if (finished) {
            UIEdgeInsets contentInset = tableView.contentInset;
            UIEdgeInsets scrollIndicatorInsets = tableView.scrollIndicatorInsets;
            // BEFORE iOS 11: bottomLayoutGuide.length
            // SINCE iOS 11: view.safeAreaInsets.bottom
            // https://stackoverflow.com/a/57878897/199360
            CGFloat bottomOffset = view.safeAreaInsets.bottom + adViewHeightMetric;
            contentInset.bottom = bottomOffset;
            scrollIndicatorInsets.bottom = bottomOffset;
            tableView.contentInset = contentInset;
            tableView.scrollIndicatorInsets = scrollIndicatorInsets;
        }
        self.adView = adView;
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
    UITableView* tableView = self.tableView;

    void(^positionFinalLocation)(void) = ^{
        // BEFORE iOS 11: bottomLayoutGuide.length
        // SINCE iOS 11: view.safeAreaInsets.bottom
        UIView* const myView = self.view;
        self.adViewBottomConstraint.constant = myView.safeAreaInsets.bottom;
        [view layoutIfNeeded];
    };
    
    void(^completeSetup)(BOOL)  = ^(BOOL finished){        
        NSArray* layoutConstraints = self.bannerModeLayoutConstraints;
        if (layoutConstraints) {
            [view removeConstraints:layoutConstraints];
            self.bannerModeLayoutConstraints = nil;
        }
        [adView removeFromSuperview];
        UIEdgeInsets contentInset = tableView.contentInset;
        UIEdgeInsets scrollIndicatorInsets = tableView.scrollIndicatorInsets;
        // BEFORE iOS 11: bottomLayoutGuide.length
        // SINCE iOS 11: view.safeAreaInsets.bottom
        UIView* const myView = self.view;
        CGFloat bottomOffset = myView.safeAreaInsets.bottom;
        contentInset.bottom = bottomOffset;
        scrollIndicatorInsets.bottom = bottomOffset;
        tableView.contentInset = contentInset;
        tableView.scrollIndicatorInsets = scrollIndicatorInsets;
    };
    
    if (animated) {
        [UIView animateWithDuration:[params[@"adViewAnimationInterval"] doubleValue] animations:positionFinalLocation completion:completeSetup];
    } else {
        positionFinalLocation();
        completeSetup(YES);
    }
    return YES;
}

@end
