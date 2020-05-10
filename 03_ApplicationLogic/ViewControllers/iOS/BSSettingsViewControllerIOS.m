//
//  BSSettingsViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-07-13.
//
//
#import <StoreKit/StoreKit.h>

#import "BSSettingsViewControllerIOS.h"
#import "SpeechTimerConstants.h"
#import "BSPangaturKeluwihan.h"
#import "BSAdvertisingManager.h"
#import "FoundationAdditions.h"
#import "BSProductItemViewModel.h"
#import "BSSettingsLogic.h"

#import "BSSettingsPresenter.h"
#import "BSSettingsViewControllerIOS_Private.h"

enum {
    BSSettingsViewControllerSectionAlert,
    BSSettingsViewControllerSectionPurchases,
    BSSettingsViewControllerSectionPurchaseMeta,
    BSSettingsViewControllerSectionInfo,
    BSSettingsViewControllerSectionEnd
};

enum {
    BSSettingsViewControllerSectionTimeMarkSound,
    BSSettingsViewControllerSectionAlertLiftToFlag,
    BSSettingsViewControllerSectionAlertEnd
};

enum {
    BSSettingsViewControllerSectionPurchasesMetaRestore,
    BSSettingsViewControllerSectionPurchasesMetaEnd
};

enum {
    BSSettingsViewControllerSectionPurchasesUpgradePro,
    BSSettingsViewControllerSectionPurchasesEnd,
};

enum {
    BSSettingsViewControllerSectionInfoTips,
    BSSettingsViewControllerSectionInfoMoreApplications,
    BSSettingsViewControllerSectionInfoAbout,
    BSSettingsViewControllerSectionInfoEnd
};


enum {
    BSSettingsViewControllerViewTagNone,
    BSSettingsViewControllerViewTagAlertTimeMarkSoundSwitch,
    BSSettingsViewControllerViewTagLiftToFlag
};



@interface BSSettingsViewControllerIOS ()
    @property (nonatomic) BOOL proUpgradeDone;
@end


@implementation BSSettingsViewControllerIOS

-(id) init
{
    return [self initWithStyle:UITableViewStyleGrouped];
}

- (void)viewDidLoad
{
    [super viewDidLoad];
//    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
//    [nc addObserver:self selector:@selector(featureValidation:) name:BSFMFeatureValidationNotification object:nil];
//
//    // Uncomment the following line to preserve selection between presentations.
//    // self.clearsSelectionOnViewWillAppear = NO;
//
//    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
//    // self.navigationItem.rightBarButtonItem = self.editButtonItem;
//#ifdef BETA_VERSION
//    self.proUpgradeDone = YES;
//#else
//    BSSettingsViewControllerIOS __weak* weakSelf = self;
//    BSFMValidateFeature(BSSpeechTimerInAppCustomSpeechTypesProductID,BSFMPurchaseInteractionOptionNone,^(BOOL enabled) {
//        BSSettingsViewControllerIOS* strongSelf = weakSelf;
//        if(!strongSelf) {
//            return;
//        }
//        strongSelf.proUpgradeDone = enabled;
//        if(strongSelf.tableView) {
//            [strongSelf.tableView reloadRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:BSSettingsViewControllerSectionPurchasesUpgradePro inSection:BSSettingsViewControllerSectionPurchases]] withRowAnimation:UITableViewRowAnimationAutomatic];
//        }
//    });
//#endif
}

- (void)viewWillAppear:(BOOL)animated;
{
    [super viewWillAppear:animated];
    [self.presenter commandRefreshProductItems];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

// MARK: - Property Access

@synthesize presenter = _presenter;

-(void) setPresenter:(BSSettingsPresenter*) p
{
    if (_presenter != p) {
        _presenter = p;
        p.output = self;
    }
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return BSSettingsViewControllerSectionEnd;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    switch (section) {
        case BSSettingsViewControllerSectionAlert:
            return BSSettingsViewControllerSectionAlertEnd;
            break;
        case BSSettingsViewControllerSectionPurchaseMeta:
            return BSSettingsViewControllerSectionPurchasesMetaEnd;
        case BSSettingsViewControllerSectionPurchases:
            return [self.presenter countOfProductItems];
            break;
        case BSSettingsViewControllerSectionInfo:
            return BSSettingsViewControllerSectionInfoEnd;
            break;
            
    }
    return 0;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section
{
    switch (section) {
        case BSSettingsViewControllerSectionAlert:
            return NSLocalizedString(@"Alerts", @"Cell Header");
            break;
        case BSSettingsViewControllerSectionPurchaseMeta:
            return @"";
            break;
        case BSSettingsViewControllerSectionPurchases:
            return NSLocalizedString(@"Purchases",@"Cell Header");
            break;
        case BSSettingsViewControllerSectionInfo:
            return NSLocalizedString(@"Info",@"Cell Header");
            break;
    }
    return nil;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    const NSInteger section = [indexPath section];
    const NSInteger row = [indexPath row];
    
    UITableViewCell* (^switchCell)(void) = ^{
        NSString* const cellID = @"switchCell";
        UITableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:cellID];
        if (!cell) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellID];
            //
            UISwitch* switchView = [[UISwitch alloc] initWithFrame:CGRectZero];
            [switchView addTarget:self
                           action:@selector(switchValueChanged:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = switchView;
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            if (@available(iOS 13,*)) {
                cell.textLabel.lineBreakMode = NSLineBreakByWordWrapping;
                cell.textLabel.numberOfLines = 0;
            }
            cell.detailTextLabel.lineBreakMode = NSLineBreakByWordWrapping;
            cell.detailTextLabel.adjustsFontSizeToFitWidth = YES;
            cell.detailTextLabel.numberOfLines = 0;
            cell.detailTextLabel.minimumScaleFactor = 0.6f;
        }
        return cell;
    };
    
    // Cell with subtitle text that takes action when tapped, no disclosure indicator
    UITableViewCell* (^detailActionCell)(void) = ^{
        NSString* const cellID = @"detailActionCell";
        UITableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:cellID];
        if (!cell) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellID];
            cell.textLabel.textColor = tableView.tintColor;
            if (@available(iOS 13,*)) {
                cell.textLabel.lineBreakMode = NSLineBreakByWordWrapping;
                cell.textLabel.numberOfLines = 0;
            }
            cell.detailTextLabel.lineBreakMode = NSLineBreakByWordWrapping;
            cell.detailTextLabel.numberOfLines = 0;
            cell.detailTextLabel.minimumScaleFactor = 0.6f;
        }
        return cell;
    };
    
    // Cell with single-line text and disclosure indicator
    UITableViewCell* (^simpleActionCell)(void) = ^{
        NSString* const cellID = @"simpleActionCell";
        UITableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:cellID];
        if (!cell) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellID];
            cell.textLabel.textColor = tableView.tintColor;
            if (@available(iOS 13,*)) {
                cell.textLabel.lineBreakMode = NSLineBreakByWordWrapping;
                cell.textLabel.numberOfLines = 0;
            }
        }
        return cell;
    };
    
    // Cell with subtitle and no disclosure indicator and does not respond to taps.
    UITableViewCell* (^detailInfoCell)(void) = ^{
        NSString* const cellID = @"detailInfoCell";
        UITableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:cellID];
        if (!cell) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellID];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.detailTextLabel.lineBreakMode = NSLineBreakByWordWrapping;
            cell.detailTextLabel.numberOfLines = 0;
            cell.detailTextLabel.minimumScaleFactor = 0.6f;
        }
        return cell;
    };

    UITableViewCell* (^productItemCell)(void) = ^{
        NSString* const cellID = @"productItemCellCell";
        UITableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:cellID];
        if (!cell) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellID];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.detailTextLabel.lineBreakMode = NSLineBreakByWordWrapping;
            cell.detailTextLabel.numberOfLines = 0;
            cell.detailTextLabel.minimumScaleFactor = 0.6f;
            UILabel* priceLabel = [[UILabel alloc] initWithFrame:CGRectMake(0,0,60,44)];
            priceLabel.numberOfLines = 1;
            priceLabel.adjustsFontSizeToFitWidth = YES;
            priceLabel.textAlignment = NSTextAlignmentRight;
            [priceLabel setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisHorizontal];
            priceLabel.translatesAutoresizingMaskIntoConstraints = NO;
            cell.accessoryView = priceLabel;
        }
        return cell;
    };

    UITableViewCell *cell;
    switch (section) {
        case BSSettingsViewControllerSectionAlert: {
            cell = switchCell();
            UISwitch* switchView = (UISwitch*) cell.accessoryView;
            
            switch (row) {
                case BSSettingsViewControllerSectionTimeMarkSound:
                    switchView.tag = BSSettingsViewControllerViewTagAlertTimeMarkSoundSwitch;
                    [switchView setOn:[self.presenter statusTimeMarkAlertEnabled]];
                    cell.textLabel.text = NSLocalizedString(@"Beep on Change", @"Cell Text");
                    cell.detailTextLabel.text = NSLocalizedString(@"Plays sound (or vibrates) when the time mark changes.", @"Cell Text");
                    break;
                case BSSettingsViewControllerSectionAlertLiftToFlag:
                    switchView.tag = BSSettingsViewControllerViewTagLiftToFlag;
                    [switchView setOn:[self.presenter statusLiftToFlagEnabled]];
                    cell.textLabel.text = NSLocalizedString(@"Lift to Flag", @"Cell Text");
                    cell.detailTextLabel.text = NSLocalizedString(@"Automatically color the entire screen as according to the current time mark (green, yellow, or red) when the device is held upright.", @"Cell Text");
                    break;
            }
        }   break;
        case BSSettingsViewControllerSectionPurchases: {
            cell = productItemCell();
            BSProductItemViewModel* productModel = [self.presenter productItemAtIndex:row];
            cell.textLabel.text = productModel.productTitle;
            cell.detailTextLabel.text = productModel.productDescription;
            switch(productModel.priceDisplayMode) {
                case BSProductPriceDisplayModePriceString: {
                    cell.accessoryType = UITableViewCellAccessoryNone;
                    UILabel* accessoryLabel = (UILabel*) cell.accessoryView;
                    accessoryLabel.text = productModel.productPrice;
                } break;
                case BSProductPriceDisplayModePriceStringStrikethrough: {
                    cell.accessoryType = UITableViewCellAccessoryNone;
                    UILabel* accessoryLabel = (UILabel*) cell.accessoryView;
                    NSString* productPrice = productModel.productPrice;
                    if (productPrice) {
                        NSDictionary* priceAttributes = @{
                            NSStrikethroughStyleAttributeName : @(NSUnderlineStyleSingle)
                        };
                        NSAttributedString* priceStr = [[NSAttributedString alloc] initWithString:productPrice attributes:priceAttributes];
                        accessoryLabel.attributedText = priceStr;
                    } else {
                        accessoryLabel.text = @"";
                    }
                } break;
                case BSProductPriceDisplayModeCheckmark:
                    cell.accessoryType = UITableViewCellAccessoryCheckmark;
                    break;
            }
//            switch (row) {
//                case BSSettingsViewControllerSectionPurchasesUpgradePro:
//                    cell.textLabel.text = NSLocalizedString(@"Upgrade: Custom Speech Types", @"Action");
//                    cell.detailTextLabel.text = NSLocalizedString(@"Allows you to define your own speech types and customize their time mark values. This will also disable advertisements.", @"Action Detail");
//                    cell.accessoryType = self.proUpgradeDone ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
//                    break;
//            }
            
        }   break;
        case BSSettingsViewControllerSectionPurchaseMeta:
            cell = detailActionCell();
            switch (row) {
                case BSSettingsViewControllerSectionPurchasesMetaRestore:
                    cell.textLabel.text = NSLocalizedString(@"Restore Purchases", @"Action");
                    cell.detailTextLabel.text = NSLocalizedString(@"Validates your current in-app purchases and re-activates features that you have purchased.", @"Action Detail");
                    break;
            }
            break;
        case BSSettingsViewControllerSectionInfo:
            switch (row) {
                case BSSettingsViewControllerSectionInfoTips:
                    cell = simpleActionCell();
                    cell.textLabel.text = NSLocalizedString(@"Tips",@"Action");
                    break;
                case BSSettingsViewControllerSectionInfoAbout: {
                    cell = detailInfoCell();

                    
                    NSDictionary* infoDictionary = [[NSBundle mainBundle] infoDictionary];
                    // TODO: choose a smaller image instead of the primary icon.
                    cell.imageView.image = [UIImage imageNamed:[infoDictionary[@"CFBundleIcons"][@"CFBundlePrimaryIcon"][@"CFBundleIconFiles"] firstObject]];
                    // setting corner radius here has no effect.
                    //cell.imageView.layer.cornerRadius = 2;
                    cell.textLabel.text = BSGetAppDisplayName();
#if BETA_VERSION
                    cell.detailTextLabel.text = [NSString stringWithFormat:NSLocalizedString(@"Beta Version %@ (%@)", @"Beta Version Info"),infoDictionary[@"CFBundleShortVersionString"],infoDictionary[@"CFBundleVersion"]];
#else
                    cell.detailTextLabel.text = [NSString stringWithFormat:NSLocalizedString(@"Version %@ (%@)", @"Version Info"),infoDictionary[@"CFBundleShortVersionString"],infoDictionary[@"CFBundleVersion"]];
#endif
                }   break;
                case BSSettingsViewControllerSectionInfoMoreApplications:
                    cell = simpleActionCell();
                    cell.textLabel.text = NSLocalizedString(@"More Applications",@"Action");
                    break;
            }
            break;
    }
    return cell;
}

/*
// Override to support conditional editing of the table view.
- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath
{
    // Return NO if you do not want the specified item to be editable.
    return YES;
}
*/

/*
// Override to support editing the table view.
- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        // Delete the row from the data source
        [tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationFade];
    }   
    else if (editingStyle == UITableViewCellEditingStyleInsert) {
        // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
    }   
}
*/

/*
// Override to support rearranging the table view.
- (void)tableView:(UITableView *)tableView moveRowAtIndexPath:(NSIndexPath *)fromIndexPath toIndexPath:(NSIndexPath *)toIndexPath
{
}
*/

/*
// Override to support conditional rearranging of the table view.
- (BOOL)tableView:(UITableView *)tableView canMoveRowAtIndexPath:(NSIndexPath *)indexPath
{
    // Return NO if you do not want the item to be re-orderable.
    return YES;
}
*/
#pragma mark Table View Delegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(@available(iOS 13.0,*)) {
        return UITableViewAutomaticDimension;
    } else {
        const NSInteger section = [indexPath section];
        switch (section) {
            case BSSettingsViewControllerSectionAlert:
                return 90;
            case BSSettingsViewControllerSectionPurchases:
                return 68;
            default:
                break;
        }
        return 44;
    }
}


- (NSIndexPath *)tableView:(UITableView *)tableView willSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    const NSInteger section = [indexPath section];
    switch (section) {
        case BSSettingsViewControllerSectionAlert:
            return nil;
            break;
    }
    return indexPath;
}


- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    const NSInteger section = [indexPath section];
    const NSInteger row = [indexPath row];
    switch (section) {
        case BSSettingsViewControllerSectionPurchaseMeta:
            switch (row) {
                case BSSettingsViewControllerSectionPurchasesMetaRestore:
                    [self.presenter commandRestoreTransactions];
                    break;
            }
        case BSSettingsViewControllerSectionPurchases:
        // todo: show purchases
            switch (row) {
                case BSSettingsViewControllerSectionPurchasesUpgradePro:
                    [self.analytics recordInAppPurchaseAttemptWithProductID:BSSpeechTimerInAppCustomSpeechTypesProductID];
#ifndef BETA_VERSION
                    BSFMValidateFeature(BSSpeechTimerInAppCustomSpeechTypesProductID,BSFMPurchaseInteractionOptionPurchaseImmediate,^(BOOL featureValid) {
                        [self.analytics recordInAppPurchaseAttemptWithProductID:BSSpeechTimerInAppCustomSpeechTypesProductID validated:featureValid];
                        self.proUpgradeDone = featureValid;
                        [tableView reloadRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:BSSettingsViewControllerSectionPurchasesUpgradePro inSection:BSSettingsViewControllerSectionPurchases]] withRowAnimation:UITableViewRowAnimationAutomatic];
                        if (featureValid) {
                            [[BSAdvertisingManager defaultInstance] stopAdvertising];
                        }
                    });
#endif
                    break;
            }
            [tableView deselectRowAtIndexPath:indexPath animated:YES];
        break;
        case BSSettingsViewControllerSectionInfo:
            switch (row) {
                case BSSettingsViewControllerSectionInfoTips:
                    [self.presenter commandShowTips];
                    break;
                case BSSettingsViewControllerSectionInfoMoreApplications:
                    [self.presenter commandShowAppStore];
                    break;
            }
            [tableView deselectRowAtIndexPath:indexPath animated:YES];
        break;
    }
}

/*
#pragma mark - Navigation

// In a story board-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender
{
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
 */

#pragma mark Notification Handlers

-(void) featureValidation:(NSNotification*) notification {
    NSDictionary* userInfo = notification.userInfo;
    //BSSpeechTimerInAppCustomSpeechTypesProductID
    NSString* featureID = userInfo[BSFMFeatureIDKey];
    if([BSSpeechTimerInAppCustomSpeechTypesProductID isEqual:featureID]){
        NSNumber* featureEnabled = userInfo[BSFMFeatureEnabledKey];
        if(featureEnabled) {
            self.proUpgradeDone = [featureEnabled boolValue];
            [self.tableView reloadRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:BSSettingsViewControllerSectionPurchasesUpgradePro inSection:BSSettingsViewControllerSectionPurchases]] withRowAnimation:UITableViewRowAnimationAutomatic];
        }
    }
}

#pragma mark Action Handlers

-(void) switchValueChanged:(id) sender
{
    if ([sender isKindOfClass:[UISwitch class]]) {
        UISwitch* switchView = sender;
        switch (switchView.tag) {
            case BSSettingsViewControllerViewTagAlertTimeMarkSoundSwitch:
                [self.presenter commandUpdateTimeMarkAlertEnabled:switchView.on];
                break;
            case BSSettingsViewControllerViewTagLiftToFlag:
                [self.presenter commandUpdateLiftToFlagEnabled:switchView.on];
                break;
        }
    }
}

// MARK: - BSSettingsPresenterOutput

-(void) presenter:(BSSettingsPresenter*) presenter didUpdateProductItemAtIndex:(NSUInteger) index
{
    [self.tableView reloadRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:index inSection:BSSettingsViewControllerSectionPurchases]] withRowAnimation:UITableViewRowAnimationAutomatic];
}

-(void) presenter:(BSSettingsPresenter*) presenter didInsertProductItemAtIndex:(NSUInteger) index;
{
    [self.tableView insertRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:index inSection:BSSettingsViewControllerSectionPurchases]] withRowAnimation:UITableViewRowAnimationAutomatic];
}

-(void) presenter:(BSSettingsPresenter*) presenter didDeleteProductItemAtIndex:(NSUInteger) index;
{
    [self.tableView deleteRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:index inSection:BSSettingsViewControllerSectionPurchases]] withRowAnimation:UITableViewRowAnimationAutomatic];
}
@end
