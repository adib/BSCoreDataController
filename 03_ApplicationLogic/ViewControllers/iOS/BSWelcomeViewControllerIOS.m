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


-(void) welcomePresenterDidUpdateContinueButton:(BSWelcomePresenter*) presenter;
{
    self.continueBarButtonItem.title = presenter.continueButtonTitle;
}


-(void) welcomePresenterDidUpdateNavigationTitle:(BSWelcomePresenter*) presenter;
{
    self.navigationItem.title = presenter.navigationTitle;
}

-(void) welcomePresenterDidUpdateOpeningSentence:(BSWelcomePresenter*) presenter;
{
    self.introTitleLabel.text = presenter.openingSentence;
}


-(void) welcomePresenterDidUpdateOpeningParagraph:(BSWelcomePresenter*) presenter;
{
    self.introDetailLabel.text = presenter.openingParagraph;
}


-(void) welcomePresenterDidUpdateSpeakerFlagTitle:(BSWelcomePresenter*) presenter;
{
    self.flagSpeakerTitleLabel.text = presenter.speakerFlagTitle;
}

-(void) welcomePresenterDidUpdateSpeakerFlagDescription:(BSWelcomePresenter*) presenter;
{
    self.flagSpeakerDetailLabel.text = presenter.speakerFlagDescription;
}

-(void) welcomePresenterDidUpdateTimeSignalTitle:(BSWelcomePresenter*) presenter;
{
    self.timeSignalTitleLabel.text = presenter.timeSignalTitle;
}

-(void) welcomePresenterDidUpdateTimeSignalDescription:(BSWelcomePresenter*) presenter;
{
    self.timeSignalDetailLabel.text = presenter.timeSignalDescription;
}

-(void) welcomePresenterDidUpdateTimerReportTitle:(BSWelcomePresenter*) presenter;
{
    self.timerReportTitleLabel.text = presenter.timerReportTitle;
}

-(void) welcomePresenterDidUpdateTimerReportDescription:(BSWelcomePresenter*) presenter;
{
    self.timerReportDetailLabel.text = presenter.timerReportDescription;
}

@end


