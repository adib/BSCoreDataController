//
//  BSSpeechTimerMainScreenViewController.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 23/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import "BSSpeechTimerMainScreenViewController.h"

#import "BSSpeechTimerMainScreenPresenter.h"

@interface BSSpeechTimerMainScreenViewController()<BSSpeechTimerMainScreenPresenterOutput>

@property (nonatomic, weak) UIViewController* contentViewController;

@end

@implementation BSSpeechTimerMainScreenViewController

-(void) loadView
{
    UIView* view = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 320, 480)];
    // Don't change `translatesAutoresizingMaskIntoConstraints` on a root view.
    // Otherwise full screen modal view controllers (`UIModalPresentationFullScreen`) would break
    // auto-layout of their _presenting_ view controllers.
    self.view = view;
}

-(void) viewDidLoad
{
    [super viewDidLoad];
    [self.presenter traitCollectionDidChangeTo:self.traitCollection from:nil];
}


-(void)traitCollectionDidChange:(UITraitCollection *)previousTraitCollection
{
    [super traitCollectionDidChange:previousTraitCollection];
    [self.presenter traitCollectionDidChangeTo:self.traitCollection from:previousTraitCollection];
}

#pragma mark Property Access

@synthesize presenter = _presenter;

-(void)setPresenter:(BSSpeechTimerMainScreenPresenter *)presenter
{
    if(presenter != _presenter) {
        _presenter = presenter;
        _presenter.output = self;
    }
}

-(void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
//    [self.view setNeedsLayout];
}

-(void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    [self.presenter viewControllerDidAppear:self];
}

#pragma mark BSSpeechTimerMainScreenPresenterOutput

-(void) configureContentViewController:(UIViewController*) contentViewController
{
    // TODO: animate if visible?
    UIViewController* oldContent = self.contentViewController;
    if (oldContent == contentViewController) {
        return;
    }
    
    UIView* myView = self.view;
    CGRect myBounds = myView.bounds;
    
    [self addChildViewController:contentViewController];
    UIView* childView = contentViewController.view;

    childView.translatesAutoresizingMaskIntoConstraints = NO;

    [childView setFrame:myBounds];
    [myView addSubview:childView];

    NSDictionary* layoutViews = NSDictionaryOfVariableBindings(childView, myView);
    NSArray* verticalConstraints = [NSLayoutConstraint constraintsWithVisualFormat:@"V:|[childView]|" options:NSLayoutFormatDirectionLeadingToTrailing metrics:nil views:layoutViews];
    NSArray* horizontalConstraints = [NSLayoutConstraint constraintsWithVisualFormat:@"H:|[childView]|" options:NSLayoutFormatDirectionLeadingToTrailing metrics:nil views:layoutViews];

    [myView addConstraints:verticalConstraints];
    [myView addConstraints:horizontalConstraints];

    [contentViewController didMoveToParentViewController:self];
    self.contentViewController = contentViewController;
    
    if(oldContent) {
        [oldContent willMoveToParentViewController:nil];
        [oldContent.view removeFromSuperview];
        [oldContent removeFromParentViewController];
        self.contentViewController = nil;
    }
    [myView setNeedsLayout];
}


@end
