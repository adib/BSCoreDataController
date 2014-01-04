//
//  BSSpeechHistoryListViewController_Phone.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-07-13.
//
//

#import "FoundationAdditions.h"
#import "BSUserInterfaceDefaults.h"
#import "BSAdvertisingManager.h"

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

-(void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    BSDebugLog(@"View appear animated: %d",animated);
    // the iPad versions doesn't show ads since it is not tab bar based.
    [[BSAdvertisingManager defaultInstance] setDelegate:self animated:animated];
}

-(void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
}

#pragma mark BSAdvertisingManagerDelegate


@end
