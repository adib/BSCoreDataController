//
//  BSSpeechTypeEditViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 11-07-13.
//
//
#import "FoundationAdditions.h"
#import "BSHumanInterfaceParameter.h"
#import "BSSpeechType.h"

#import "BSSpeechTypeEditViewControllerIOS.h"
#import "BSSpeechTypeEditViewController_Pad.h"
#import "BSSpeechTypeEditViewController_Phone.h"
#import "BSSpeechTimeMarkCellIOS.h"
#import "BSTextFieldCellIOS.h"
#import "BSTimerPickerCellIOS.h"
#import "BSTimerPickerViewIOS.h"

@interface BSSpeechTypeEditViewControllerIOS () <UITextFieldDelegate,BSTimerPickerViewIOSDelegate>

@property (nonatomic,strong) NSIndexPath* timerPickerCellIndexPath;

@end

enum BSSpeechTypeEditSection {
    BSSpeechTypeEditSectionSpeechTypeName,
    BSSpeechTypeEditSectionSpeechTimingNormal,
    BSSpeechTypeEditSectionSpeechTimingOvertime,
    BSSpeechTypeEditSectionEnd
};

enum BSSpeechTypeEditSpeechTimingNormal {
    BSSpeechTypeEditSpeechTimingNormalGreen,
    BSSpeechTypeEditSpeechTimingNormalYellow,
    BSSpeechTypeEditSpeechTimingNormalRed,
    BSSpeechTypeEditSpeechTimingNormalEnd
};

enum BSSpeechTypeEditSpeechTimingOvertime {
    BSSpeechTypeEditSpeechTimingOvertimeBlink,
    BSSpeechTypeEditSpeechTimingOvertimeStop,
    BSSpeechTypeEditSpeechTimingOvertimeEnd
};

enum BSSpeechTypeEditViewTag {
    BSSpeechTypeEditViewTagSpeechTypeTextField = 1
};

@implementation BSSpeechTypeEditViewControllerIOS {
    BSSpeechTimeMark _editingTimeMark;
}

+(NSString*) speechTypeNameCell
{
    return @"speechTypeNameCell";
}

+(NSString*) speechTimeMarkCell
{
    return @"speechTimeMarkCell";
}

+(NSString*) timerPickerCell
{
    return @"timerPickerCell";
}

-(NSInteger) contentRowForIndexPath:(NSIndexPath*) indexPath
{
    NSIndexPath* const timerPickerCellIndexPath = self.timerPickerCellIndexPath;
    if (timerPickerCellIndexPath && [timerPickerCellIndexPath section] == [indexPath section] && [timerPickerCellIndexPath row] < [indexPath row]) {
        // timer picker is above the index path row. return the correct offset
        return [indexPath row] - 1;
    } else {
        return [indexPath row];
    }
}

#pragma mark NSObject

-(id)init
{
    return [self initWithStyle:UITableViewStyleGrouped];
}

- (void)viewDidLoad
{
    [super viewDidLoad];

    // Uncomment the following line to preserve selection between presentations.
    // self.clearsSelectionOnViewWillAppear = NO;
 
    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
    // self.navigationItem.rightBarButtonItem = self.editButtonItem;
    UITableView* tableView = self.tableView;
    [tableView registerClass:[BSSpeechTimeMarkCellIOS class] forCellReuseIdentifier:[[self class] speechTimeMarkCell]];
    [tableView registerClass:[BSTextFieldCellIOS class] forCellReuseIdentifier:[[self class] speechTypeNameCell]];
    [tableView registerClass:[BSTimerPickerCellIOS class] forCellReuseIdentifier:[[self class] timerPickerCell]];
    
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

+(instancetype)new
{
    if ([UIDevice currentDevice].userInterfaceIdiom == UIUserInterfaceIdiomPad) {
        return [[BSSpeechTypeEditViewController_Pad alloc] init];
    } else {
        return [[BSSpeechTypeEditViewController_Phone alloc] init];
    }
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    // Return the number of sections.
    return BSSpeechTypeEditSectionEnd;
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    NSInteger rows = 0;
    NSIndexPath* const timerPickerCellIndexPath = self.timerPickerCellIndexPath;
    switch (section) {
        case BSSpeechTypeEditSectionSpeechTypeName:
            rows = 1;
            break;
        case BSSpeechTypeEditSectionSpeechTimingNormal:
            rows = BSSpeechTypeEditSpeechTimingNormalEnd;
            if (timerPickerCellIndexPath  && [timerPickerCellIndexPath section] == section) {
                rows++;
            }
            break;
        case BSSpeechTypeEditSectionSpeechTimingOvertime:
            rows =  BSSpeechTypeEditSpeechTimingOvertimeEnd;
            if (timerPickerCellIndexPath && [timerPickerCellIndexPath section] == section) {
                rows++;
            }
            break;
    }
    return rows;
}


- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section
{
    switch (section) {
        case BSSpeechTypeEditSectionSpeechTypeName:
            return NSLocalizedString(@"Speech Type",@"Speech Type Edit");
        case BSSpeechTypeEditSectionSpeechTimingNormal:
            return NSLocalizedString(@"Timings",@"Speech Type Edit");
        case BSSpeechTypeEditSectionSpeechTimingOvertime:
            return NSLocalizedString(@"Overtime",@"Speech Type Edit");
    }
    return @"";
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    const NSInteger section = [indexPath section];
    BSHumanInterfaceParameter* const params = [BSHumanInterfaceParameter defaultInstance];
    NSIndexPath* const timerPickerCellIndexPath = self.timerPickerCellIndexPath;

    if (timerPickerCellIndexPath && [timerPickerCellIndexPath section] == section && [timerPickerCellIndexPath row] == [indexPath row]) {
        BSTimerPickerCellIOS* timerPickerCell = [tableView dequeueReusableCellWithIdentifier:[[self class] timerPickerCell] forIndexPath:indexPath];
        timerPickerCell.timerPickerView.delegate = self;
        return timerPickerCell;
    } else {
        switch (section) {
            case BSSpeechTypeEditSectionSpeechTypeName: {
                BSTextFieldCellIOS* textCell = [tableView dequeueReusableCellWithIdentifier:[[self class] speechTypeNameCell] forIndexPath:indexPath];
                UITextField* textField = textCell.textField;
                textField.text = self.speechType.speechTypeName;
                textField.placeholder = NSLocalizedString(@"Speech type name", @"Speech Type Placeholder");
                textField.tag = BSSpeechTypeEditViewTagSpeechTypeTextField;
                textField.clearsOnBeginEditing = NO;
                textField.clearsOnInsertion = NO;
                textField.clearButtonMode = UITextFieldViewModeWhileEditing;
                textField.returnKeyType = UIReturnKeyDone;
                textField.enablesReturnKeyAutomatically = YES;
                textField.autocapitalizationType = UITextAutocapitalizationTypeWords;
                textField.delegate = self;
                return textCell;
            }   break;
            case BSSpeechTypeEditSectionSpeechTimingNormal: {
                    BSSpeechTimeMarkCellIOS* timeMarkCell = [tableView dequeueReusableCellWithIdentifier:[[self class] speechTimeMarkCell] forIndexPath:indexPath];
                    switch ([self contentRowForIndexPath:indexPath]) {
                        case BSSpeechTypeEditSpeechTimingNormalGreen:
                            timeMarkCell.timerIndicatorGreenLabel.backgroundColor = params[@"timerIndicatorGreenBackgroundColor"];
                            timeMarkCell.timerIndicatorGreenLabel.text = NSLocalizedString(@"Green", @"Time Mark");
                            timeMarkCell.timerNumericDisplayLabel.text = self.speechType.timeMarkGreenLabel;
                            //timeMarkCell.tag = BSSpeechTimeMarkGreen;
                            break;
                        case BSSpeechTypeEditSpeechTimingNormalYellow:
                            timeMarkCell.timerIndicatorYellowLabel.backgroundColor = params[@"timerIndicatorYellowBackgroundColor"];
                            timeMarkCell.timerIndicatorYellowLabel.text = NSLocalizedString(@"Yellow", @"Time Mark");
                            timeMarkCell.timerNumericDisplayLabel.text = self.speechType.timeMarkYellowLabel;
                            //timeMarkCell.tag = BSSpeechTimeMarkYellow;
                            break;
                        case BSSpeechTypeEditSpeechTimingNormalRed:
                            timeMarkCell.timerIndicatorRedLabel.backgroundColor = params[@"timerIndicatorRedBackgroundColor"];
                            timeMarkCell.timerIndicatorRedLabel.text = NSLocalizedString(@"Red", @"Time Mark");
                            timeMarkCell.timerNumericDisplayLabel.text = self.speechType.timeMarkRedLabel;
                            //timeMarkCell.tag = BSSpeechTimeMarkRed;
                            break;
                    }
                    return timeMarkCell;
                }   break;
            case BSSpeechTypeEditSectionSpeechTimingOvertime: {
                    BSSpeechTimeMarkCellIOS* timeMarkCell = [tableView dequeueReusableCellWithIdentifier:[[self class] speechTimeMarkCell] forIndexPath:indexPath];
                    switch ([self contentRowForIndexPath:indexPath]) {
                        case BSSpeechTypeEditSpeechTimingOvertimeBlink:
                            timeMarkCell.timerIndicatorGreenLabel.backgroundColor = params[@"timerIndicatorGreenBackgroundColor"];
                            timeMarkCell.timerIndicatorGreenLabel.text = NSLocalizedString(@"Blink", @"Time Mark");
                            timeMarkCell.timerIndicatorYellowLabel.backgroundColor = params[@"timerIndicatorYellowBackgroundColor"];
                            timeMarkCell.timerIndicatorYellowLabel.text = NSLocalizedString(@"Blink", @"Time Mark");
                            timeMarkCell.timerIndicatorRedLabel.backgroundColor = params[@"timerIndicatorRedBackgroundColor"];
                            timeMarkCell.timerIndicatorRedLabel.text = NSLocalizedString(@"Blink", @"Time Mark");
                            timeMarkCell.timerNumericDisplayLabel.text = self.speechType.timeMarkBlinkLabel;
                            //timeMarkCell.tag = BSSpeechTimeMarkBlink;
                            break;
                        case BSSpeechTypeEditSpeechTimingOvertimeStop: {
                            timeMarkCell.timerIndicatorGreenLabel.text = NSLocalizedString(@"Stop", @"Time Mark");
                            timeMarkCell.timerIndicatorYellowLabel.text = NSLocalizedString(@"Stop", @"Time Mark");
                            timeMarkCell.timerIndicatorRedLabel.text = NSLocalizedString(@"Stop", @"Time Mark");
                            timeMarkCell.timerNumericDisplayLabel.text = self.speechType.timeMarkStopLabel;
                            //timeMarkCell.tag = BSSpeechTimeMarkStop;
                            break;
                        }
                    }
                    return timeMarkCell;
                }
                break;
        }
    }
    return nil;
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

#pragma mark UITableViewDelegate

// TODO: fix this

- (NSIndexPath *)tableView:(UITableView *)tableView willSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    BSDebugLog(@"indexPath: %@",indexPath);
    /*
     */
    return indexPath;
}


- (NSIndexPath *)tableView:(UITableView *)tableView willDeselectRowAtIndexPath:(NSIndexPath *)indexPath
{
    BSDebugLog(@"indexPath: %@",indexPath);
    
    /*
     */
    return indexPath;
}


- (void)tableView:(UITableView *)tableView didDeselectRowAtIndexPath:(NSIndexPath *)indexPath
{
    BSDebugLog(@"indexPath: %@",indexPath);
    NSIndexPath* const timerPickerCellIndexPath = self.timerPickerCellIndexPath;
    /*
    if (timerPickerCellIndexPath) {
        self.timerPickerCellIndexPath = nil;
        [tableView deleteRowsAtIndexPaths:@[timerPickerCellIndexPath] withRowAnimation:UITableViewRowAnimationAutomatic];
    }
     */
}


- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    BSDebugLog(@"indexPath: %@",indexPath);
    const NSInteger section = [indexPath section];
    UITableViewCell* selectedCell = [tableView cellForRowAtIndexPath:indexPath];
    switch (section) {
        case BSSpeechTypeEditSectionSpeechTimingNormal:
        case BSSpeechTypeEditSectionSpeechTimingOvertime: {
            NSIndexPath* timerPickerCellIndexPath = self.timerPickerCellIndexPath;
            [tableView beginUpdates];
            int offset = 1;
            BOOL insertTimerPicker = YES;
            if (timerPickerCellIndexPath) {
                [tableView deleteRowsAtIndexPaths:@[timerPickerCellIndexPath] withRowAnimation:UITableViewRowAnimationAutomatic];
                if (section == [timerPickerCellIndexPath section]) {
                    if([indexPath row] == [timerPickerCellIndexPath row] - 1) {
                        // just close the current row.
                        self.timerPickerCellIndexPath = nil;
                        insertTimerPicker = NO;
                    } else {
                        offset = 0;
                    }
                }
            }
            if (insertTimerPicker) {
                timerPickerCellIndexPath = [NSIndexPath indexPathForRow:[indexPath row]+offset inSection:section];
                self.timerPickerCellIndexPath = timerPickerCellIndexPath;
                [tableView insertRowsAtIndexPaths:@[timerPickerCellIndexPath] withRowAnimation:UITableViewRowAnimationAutomatic];
            }
            [tableView endUpdates];
            if (insertTimerPicker) {
                [tableView scrollToRowAtIndexPath:timerPickerCellIndexPath atScrollPosition:UITableViewScrollPositionNone animated:YES];
                /*
                UITableViewCell* timerPickerCell = [tableView cellForRowAtIndexPath:timerPickerCellIndexPath];
                
                if ([timerPickerCell isKindOfClass:[BSTimerPickerCellIOS class]]) {
                    BSTimerPickerCellIOS* cell = (BSTimerPickerCellIOS*) timerPickerCell;
                    cell.timerPickerView.tag = selectedCell.tag;
                }*/
            }
        } break;
    }

}


- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if ([self.timerPickerCellIndexPath isEqual:indexPath]) {
        return 216;
    }
    return 44;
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
#pragma mark UITextFieldDelegate

- (BOOL)textFieldShouldReturn:(UITextField *)textField
{
    if (textField.tag == BSSpeechTypeEditViewTagSpeechTypeTextField) {
        [textField resignFirstResponder];
    }
    return YES;
}

- (void)textFieldDidEndEditing:(UITextField *)textField
{
    if (textField.tag == BSSpeechTypeEditViewTagSpeechTypeTextField) {
        BSDebugLog(@"End editing of speech type");
        self.speechType.speechTypeName = textField.text;
    }
}

#pragma mark BSTimerPickerViewIOSDelegate

/*
-(void) timerPickerViewSelectedTimeDidChange:(BSTimerPickerViewIOS*) timerPickerView;
{
    UIView* cell = timerPickerView;
    UITableViewCell* parentCell = nil;
    for (;;) {
        UIView* parent = cell.superview;
        if (!parent) {
            break;
        } else if ([parent isKindOfClass:[UITableViewCell class]]) {
            parentCell = (UITableViewCell*)parent;
            break;
        }
        cell = parent;
    }
    if (parentCell) {
        NSIndexPath
    }
    switch (timerPickerView.tag) {
        case BSSpeechTimeMarkGreen:
            self.speechType.timeMarkGreenValue = timerPickerView.selectedTime;
            break;
    }
}
*/
-(void) timerPickerViewSelectedTimeDidChange:(BSTimerPickerViewIOS*) timerPickerView;
{
    NSIndexPath* timerPickerCellIndexPath = self.timerPickerCellIndexPath;
    if (!timerPickerCellIndexPath) {
        return;
    }
    const NSInteger section = [timerPickerCellIndexPath section];
    const NSInteger contentRow = [timerPickerCellIndexPath row] - 1;
    BOOL reload = NO;
    switch (section) {
        case BSSpeechTypeEditSectionSpeechTimingNormal:
            switch (contentRow) {
                case BSSpeechTypeEditSpeechTimingNormalGreen:
                    self.speechType.timeMarkGreenValue = timerPickerView.selectedTime;
                    reload = YES;
                    break;
                case BSSpeechTypeEditSpeechTimingNormalYellow:
                    self.speechType.timeMarkYellowValue = timerPickerView.selectedTime;
                    reload = YES;
                    break;
                case BSSpeechTypeEditSpeechTimingNormalRed:
                    self.speechType.timeMarkRedValue = timerPickerView.selectedTime;
                    reload = YES;
                    break;
            }
            break;
        case BSSpeechTypeEditSectionSpeechTimingOvertime:
            switch (contentRow) {
                case BSSpeechTypeEditSpeechTimingOvertimeBlink:
                    self.speechType.timeMarkBlinkValue = timerPickerView.selectedTime;
                    reload = YES;
                    break;
                case BSSpeechTypeEditSpeechTimingOvertimeStop:
                    self.speechType.timeMarkStopValue = timerPickerView.selectedTime;
                    reload = YES;
                    break;
            }
            break;
    }
    if (reload) {
        NSIndexPath* reloadIndexPath = [NSIndexPath indexPathForRow:contentRow inSection:section];
        [self.tableView reloadRowsAtIndexPaths:@[reloadIndexPath] withRowAnimation:UITableViewRowAnimationNone];
    }
}
@end
