//
//  BSWelcomeViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 17/5/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import "BSWelcomeViewControllerIOS.h"
#import "BSWelcomePresenter.h"
#import "BSUserPermissionSetupViewControllerIOS.h"
#import "BSUserPermissionSetupPresenter.h"

@interface BSWelcomeViewControllerIOS ()<BSWelcomePresenterOutput>

@property (weak, nonatomic) IBOutlet UILabel *introTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *introDetailLabel;
@property (weak, nonatomic) IBOutlet UILabel *timeSignalTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *timeSignalDetailLabel;
@property (weak, nonatomic) IBOutlet UILabel *flagSpeakerTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *flagSpeakerDetailLabel;
@property (weak, nonatomic) IBOutlet UILabel *timerReportTitleLabel;
@property (weak, nonatomic) IBOutlet UILabel *timerReportDetailLabel;

@property (weak, nonatomic) IBOutlet UIBarButtonItem *continueBarButtonItem;

@end

@implementation BSWelcomeViewControllerIOS

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self.presenter setupOutput];
}

#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
    UIViewController* destCtrl = segue.destinationViewController;
    if ([destCtrl isKindOfClass:[BSUserPermissionSetupViewControllerIOS class]]) {
        BSUserPermissionSetupViewControllerIOS* notificationCtrl = (BSUserPermissionSetupViewControllerIOS*) destCtrl;
        notificationCtrl.presenter = [BSUserPermissionSetupPresenter new];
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


- (void)setContinueButtonTitle:(nonnull NSString *)title
{
    self.continueBarButtonItem.title = title;
}


- (void)setNavigationTitle:(nonnull NSString *)title
{
    self.navigationItem.title = title;
}

- (void)setOpeningSentence:(nonnull NSString *)openingSentence paragraph:(nonnull NSString *)paragraph
{
    self.introTitleLabel.text = openingSentence;
    self.introDetailLabel.text = paragraph;
}


- (void)setSpeakerFlagTitle:(nonnull NSString *)title description:(nonnull NSString *)description
{
    self.flagSpeakerTitleLabel.text = title;
    self.flagSpeakerDetailLabel.text = description;
}


- (void)setTimeSignalTitle:(nonnull NSString *)title description:(nonnull NSString *)description
{
    self.timeSignalTitleLabel.text = title;
    self.timeSignalDetailLabel.text = description;
}


- (void)setTimerReportTitle:(nonnull NSString *)title description:(nonnull NSString *)description
{
    self.timerReportTitleLabel.text = title;
    self.timerReportDetailLabel.text = description;
}

@end


