//
//  BSSpeechHistoryListViewController_Pad.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-07-13.
//
//

#import "BSSpeechHistoryListViewController_Pad.h"
#import "BSSpeechHistoryListViewControllerIOS_Protected.h"

@interface BSSpeechHistoryListViewController_Pad ()

@end

@implementation BSSpeechHistoryListViewController_Pad


-(id)init
{
    if ((self = [super init])) {
        
    }
    return self;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

-(void) layoutNavigationButtons
{
    UINavigationItem* navigationItem = self.navigationItem;
    navigationItem.leftBarButtonItems = @[
                                          self.composeButton,
                                          self.clearButton
                                          ];
}


- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
