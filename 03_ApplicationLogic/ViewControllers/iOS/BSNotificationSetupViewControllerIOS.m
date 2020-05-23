//
//  BSNotificationSetupViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 17/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import "BSNotificationSetupViewControllerIOS.h"
#import "BSNotificationSetupPresenter.h"

@interface BSNotificationSetupViewControllerIOS ()<BSNotificationSetupPresenterOutput>

@property (weak, nonatomic) IBOutlet UILabel *notificationInfoLabel;

@property (weak, nonatomic) IBOutlet UIButton *notificationButton;

@end

@implementation BSNotificationSetupViewControllerIOS

- (void)viewDidLoad {
    [super viewDidLoad];
    if (@available(iOS 10,*)) {
        self.notificationInfoLabel.adjustsFontForContentSizeCategory = YES;
    }
    
    // Do any additional setup after loading the view.
    [self.presenter configureOutput];
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

// MARK: - Actions

- (IBAction)tapNotificationButton:(id)sender
{
    [self.presenter commandEnableNotification];
}

- (IBAction)dismiss:(id)sender
{
    [self.presenter commandOnboardingCompleted];
}


// MARK: - Properties

-(void)setPresenter:(BSNotificationSetupPresenter *)presenter
{
    if (_presenter != presenter) {
        _presenter = presenter;
        if (presenter) {
            presenter.output = self;
        }
    }
}

// MARK: - BSNotificationSetupPresenterOutput

-(void) setEnableNotificationButtonText:(NSString*) text enabled:(BOOL)enabled;
{
    [self.notificationButton setTitle:text forState:UIControlStateNormal];
    [self.notificationButton setTitle:text forState:UIControlStateHighlighted];
    [self.notificationButton setEnabled:enabled];
}

-(void) setNotificationInfoText:(NSString*) text;
{
    self.notificationInfoLabel.text = text;
}

-(void) dismiss;
{
    [self dismissViewControllerAnimated:YES completion:nil];
}


@end
