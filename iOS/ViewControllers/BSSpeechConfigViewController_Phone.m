//
//  BSSpeechConfigViewController_Phone.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-07-13.
//
//

#import "FoundationAdditions.h"
#import "BSSpeechConfigViewController_Phone.h"
#import "BSSpeechConfigViewControllerIOS_Protected.h"

@interface BSSpeechConfigViewController_Phone ()

@end

@implementation BSSpeechConfigViewController_Phone

-(void)viewDidLoad
{
    [super viewDidLoad];
}


-(void) configureNavigationButtons
{
    self.navigationItem.leftBarButtonItem = self.editButtonItem;
    self.navigationItem.rightBarButtonItem = self.addButton;
}


-(void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    DDLogDebug(@"View appear animated: %d",animated);
    // the iPad versions doesn't show ads since it is not tab bar based.
    [[BSAdvertisingManager defaultInstance] setDelegate:self animated:animated];
}

@end
