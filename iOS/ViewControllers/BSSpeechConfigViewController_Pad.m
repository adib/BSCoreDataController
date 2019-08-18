//
//  BSSpeechConfigViewController_Pad.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-07-13.
//
//

#import "BSSpeechConfigViewController_Pad.h"
#import "BSSpeechConfigViewControllerIOS_Protected.h"

@interface BSSpeechConfigViewController_Pad ()

@end

@implementation BSSpeechConfigViewController_Pad

- (void)viewDidLoad
{
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}



-(void) configureNavigationButtons
{
    self.navigationItem.leftBarButtonItems = @[
                                            self.addButton,
                                            self.editButtonItem
                                            ];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
