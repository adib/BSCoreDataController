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


- (void)willAnimateRotationToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation duration:(NSTimeInterval)duration
{
    [super willAnimateRotationToInterfaceOrientation:interfaceOrientation duration:duration];
    UIView* adView = self.adView;
    if (adView) {
        CGRect adViewFrame = adView.frame;
        NSLayoutConstraint* adViewBottomConstraint = self.adViewBottomConstraint;
        if (UIInterfaceOrientationIsLandscape(interfaceOrientation)) {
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
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    NSDictionary* layoutMetrics = [params layoutMetrics];
    CGFloat adViewHeightMetric = [layoutMetrics[@"adViewHeightMetric"] floatValue];
    
    UITableView* tableView = self.tableView;
    UIView* view = self.view;
    id<UILayoutSupport> bottomLayoutGuide = self.bottomLayoutGuide;

    [view insertSubview:adView aboveSubview:tableView];
    
    adView.translatesAutoresizingMaskIntoConstraints = NO;
    NSMutableArray* layoutConstraints = [NSMutableArray new];
    NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,adView,tableView);
    [layoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|[adView]|" options:0 metrics:layoutMetrics views:viewBindings]];
    [layoutConstraints addObject:[NSLayoutConstraint constraintWithItem:adView attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:adViewHeightMetric]];
    NSLayoutConstraint* adViewBottomConstraint = [NSLayoutConstraint constraintWithItem:adView attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:bottomLayoutGuide attribute:NSLayoutAttributeTop multiplier:1 constant:0];
    [layoutConstraints addObject:adViewBottomConstraint];
    [view addConstraints:layoutConstraints];
    self.bannerModeLayoutConstraints = layoutConstraints;
    self.adViewBottomConstraint = adViewBottomConstraint;

    DDLogDebug(@"Added constraints: %@",layoutConstraints);
    
    void(^positionInitialLocation)(void) =  ^{
        adViewBottomConstraint.constant = [bottomLayoutGuide length];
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
            CGFloat bottomOffset = [bottomLayoutGuide length] + adViewHeightMetric;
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
    id<UILayoutSupport> bottomLayoutGuide = self.bottomLayoutGuide;

    void(^positionFinalLocation)(void) = ^{
        self.adViewBottomConstraint.constant = [bottomLayoutGuide length];
        [view layoutIfNeeded];
    };
    
    void(^completeSetup)(BOOL)  = ^(BOOL finished){
        //tableView.contentInset = tableViewInsets;
        
        NSArray* layoutConstraints = self.bannerModeLayoutConstraints;
        if (layoutConstraints) {
            [view removeConstraints:layoutConstraints];
            self.bannerModeLayoutConstraints = nil;
        }
        [adView removeFromSuperview];
        UIEdgeInsets contentInset = tableView.contentInset;
        UIEdgeInsets scrollIndicatorInsets = tableView.scrollIndicatorInsets;
        CGFloat bottomOffset = [bottomLayoutGuide length];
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
