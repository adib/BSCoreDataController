//
//  BSSpeechHistoryListViewController_Phone.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-07-13.
//
//

#import "FoundationAdditions.h"
#import "BSUserInterfaceDefaults.h"

#import "BSSpeechHistoryListViewControllerIOS_Protected.h"
#import "BSSpeechHistoryListViewController_Phone.h"

@interface BSSpeechHistoryListViewController_Phone ()<BSAdvertisingManagerDelegate>

@property (nonatomic,strong) NSArray* adViewLayoutConstraints;

@end

@implementation BSSpeechHistoryListViewController_Phone


-(id)init
{
    if (self = [super init]) {
    }
    return self;
}

-(void)viewDidLoad
{
    [super viewDidLoad];
}

-(void) layoutNavigationButtons
{
    UINavigationItem* navigationItem = self.navigationItem;
    navigationItem.leftBarButtonItem = self.clearButton;
    navigationItem.rightBarButtonItem = self.composeButton;
}

-(void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    DDLogDebug(@"View appear animated: %d",animated);
    [[BSAdvertisingManager defaultInstance] setDelegate:self animated:animated];
}




@end
