//
//  BSWelcomeViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 17/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import "BSWelcomeViewControllerIOS.h"
#import "BSWelcomePresenter.h"
#import "BSNotificationSetupViewControllerIOS.h"
#import "BSNotificationSetupPresenter.h"

@interface BSWelcomeViewControllerIOS ()<BSWelcomePresenterOutput>

@end

@implementation BSWelcomeViewControllerIOS

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
}

#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
    UIViewController* destCtrl = segue.destinationViewController;
    if ([destCtrl isKindOfClass:[BSNotificationSetupViewControllerIOS class]]) {
        BSNotificationSetupViewControllerIOS* notificationCtrl = (BSNotificationSetupViewControllerIOS*) destCtrl;
        notificationCtrl.presenter = [BSNotificationSetupPresenter new];
    }
}

// MARK: - Properties

-(void)setPresenter:(BSWelcomePresenter *)presenter
{
    if (_presenter != presenter) {
        _presenter = presenter;
        if (presenter) {
            presenter.output = self;
        }
    }
}

@end
