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
@property (nonatomic) UIEdgeInsets normalTableViewInset;
@property (nonatomic,weak) NSLayoutConstraint* adViewBottomConstraint;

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
    view.backgroundColor = [UIColor blueColor];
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

- (void)viewDidLoad
{
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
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
    
    UITableView* tableView = self.tableView;
    UIView* view = self.view;
    CGRect viewBounds = view.bounds;

    [view insertSubview:adView aboveSubview:tableView];
    UIEdgeInsets tableViewInset = tableView.contentInset;

    [adView sizeToFit];
    CGRect adViewFinalFrame = adView.frame;
    adViewFinalFrame.size.width = viewBounds.size.width;
    adViewFinalFrame.origin.x = viewBounds.origin.x;
    adViewFinalFrame.origin.y = viewBounds.origin.y + viewBounds.size.height - adViewFinalFrame.size.height - tableViewInset.bottom;

    CGRect tableViewFinalFrame = tableView.frame;
    tableViewFinalFrame.size.height = viewBounds.size.height - adViewFinalFrame.size.height;
    
    void(^positionInitialLocation)() =  ^{
        CGRect adViewInitialFrame = adViewFinalFrame;
        adViewInitialFrame.origin.y = viewBounds.origin.y + viewBounds.size.height;
        adView.frame = adViewInitialFrame;
    };
    
    void(^positionFinalLocation)() = ^{
        adView.frame = adViewFinalFrame;
        tableView.frame = tableViewFinalFrame;
        BSDebugLog(@"final frame. adView: %@ tableView: %@",NSStringFromCGRect(adViewFinalFrame),NSStringFromCGRect(tableViewFinalFrame));
    };
    
    void(^completeSetup)(BOOL)  = ^(BOOL finished){
        if (finished) {
            NSMutableArray* layoutConstraints = [NSMutableArray new];
            NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,adView,tableView);
            [layoutConstraints addObjectsFromArray:[NSLayoutConstraint constraintsWithVisualFormat:@"H:|[adView]|" options:0 metrics:layoutMetrics views:viewBindings]];
            NSLayoutConstraint* adViewBottomConstraint = [NSLayoutConstraint constraintWithItem:adView attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:view attribute:NSLayoutAttributeBottom multiplier:1 constant:tableViewInset.bottom];
            [layoutConstraints addObject:adViewBottomConstraint];
            self.adViewBottomConstraint = adViewBottomConstraint;
            
            [view addConstraints:layoutConstraints];
            self.bannerModeLayoutConstraints = layoutConstraints;
            UIEdgeInsets tableViewNewInset = tableViewInset;
            tableViewNewInset.bottom -= adViewFinalFrame.size.height;
            tableView.contentInset = tableViewNewInset;
            BSDebugLog(@"Added constraints: %@",layoutConstraints);
        }
        self.normalTableViewInset = tableViewInset;
    };
    
    if (animated) {
        positionInitialLocation();
        [UIView animateWithDuration:[params[@"adViewAnimationInterval"] doubleValue] animations:^{
            positionFinalLocation();
        } completion:^(BOOL finished) {
            completeSetup(finished);
        }];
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
    CGRect viewBounds = view.bounds;
    
    CGRect adViewFinalFrame = adView.frame;
    adViewFinalFrame.origin.y = viewBounds.origin.y + viewBounds.size.height;
    
    CGRect tableViewFinalFrame = tableView.frame;
    tableViewFinalFrame.size.height = viewBounds.size.height;
    
    void(^positionFinalLocation)() = ^{
        adView.frame = adViewFinalFrame;
        tableView.frame = tableViewFinalFrame;
    };
    
    void(^completeSetup)()  = ^{
        [adView removeFromSuperview];
        self.bannerModeLayoutConstraints = nil;
        tableView.contentInset = self.normalTableViewInset;
    };
    
    NSArray* layoutConstraints = self.bannerModeLayoutConstraints;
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

@end
