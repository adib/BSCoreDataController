//
//  BSSpeechHistoryListViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-07-13.
//
//
#import <MessageUI/MessageUI.h>
#import "FoundationAdditions.h"
#import "BSSpeechHistoryListViewControllerIOS.h"
#import "BSSpeechHistoryLogic.h"
#import "BSSpeechHistoryCellViewIOS.h"
#import "SpeechTimerConstants.h"
#import "BSSpeechHistoryReport.h"
#import "BSSpeechTimerDataController.h"
#import "BSAdvertisingManager.h"
#import "SpeechReportFactory.h"

#import "BSSpeechHistoryListViewControllerIOS_Protected.h"


@implementation BSSpeechHistoryListViewControllerIOS

-(void) reloadIfVisible
{
    if (self.viewVisible) {
        [self.tableView reloadData];
        self.needsReload = NO;
    } else {
        self.needsReload = YES;
    }
}

#pragma mark Notification Handlers

-(void) reloadSpeechHistory:(NSNotification*) notification
{
    if (notification.object != self.speechHistoryLogic) {
        return;
    }
    [self reloadIfVisible];
}


-(void) documentAvailable:(NSNotification*) notification
{
    // TOOD: Move this into the _presenter_.
    BSSpeechTimerDataController* ctrl = notification.object;
    if (ctrl.managedObjectContext == self.speechHistoryLogic.managedObjectContext) {
        [self reloadIfVisible];
    }
}

-(void) contentSizeCategoryDidChange:(NSNotification*) notification
{
    UITableView* tableView = self.tableView;
    tableView.rowHeight = [BSSpeechHistoryCellViewIOS defaultHeight];
    [self reloadIfVisible];
}


#pragma mark Property Access

#pragma mark UIViewController


- (void)viewDidLoad
{
    [super viewDidLoad];
    
    
    UIBarButtonItem* clearButton = [[UIBarButtonItem alloc]  initWithBarButtonSystemItem:UIBarButtonSystemItemTrash target:self action:@selector(onClearButtonTapped:)];
    UIBarButtonItem* composeButton = [[UIBarButtonItem alloc]  initWithBarButtonSystemItem:UIBarButtonSystemItemCompose target:self action:@selector(onExportButtonTapped:)];

    self.clearButton = clearButton;
    self.composeButton = composeButton;
    [self layoutNavigationButtons];
    
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(documentAvailable:) name:BSSpeechTimerDataAvailableNotification object:nil];
    [nc addObserver:self selector:@selector(reloadSpeechHistory:) name:BSSpeechHistoryLogicReloadHistoryNotification object:nil];
    [nc addObserver:self selector:@selector(contentSizeCategoryDidChange:) name:UIContentSizeCategoryDidChangeNotification object:nil];
    self.needsReload = YES;
}

-(void)layoutNavigationButtons
{
    // overridden by subclasses
}



- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    if (!self.viewVisible) {
        [self.speechHistoryLogic clearData];
        self.needsReload = YES;
    }
}

-(void) viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    self.viewVisible = YES;
    if (self.needsReload) {
        [self.tableView reloadData];
        self.needsReload = NO;
    }
}


-(void) viewDidDisappear:(BOOL)animated
{
    [super viewDidDisappear:animated];
    self.viewVisible = NO;
}

#pragma mark NSObject

-(id) init
{
    return [self initWithStyle:UITableViewStyleGrouped];
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark UIViewController

-(void)encodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super encodeRestorableStateWithCoder:coder];
}

-(void)decodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super decodeRestorableStateWithCoder:coder];
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    NSInteger count =  self.speechHistoryLogic.countOfHistoryLabels;
    DDLogDebug(@"section count: %d",(int)count);
    return count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    NSInteger rows = [self.speechHistoryLogic countOfSpeechTimersAtHistoryIndex:section];
    DDLogDebug(@"section: %d rows: %d",(int) section,(int) rows);
    return rows;
}

-(NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section
{
    BSSpeechHistoryLogic* historyLogic = self.speechHistoryLogic;
 	NSUInteger count = [historyLogic countOfHistoryLabels];
	if (section < count) {
        return [historyLogic formattedHistoryLabelAtIndex:section];
    }
    return NSLocalizedString(@"(empty)",@"Empty list");
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString* const historyCellID = @"speechHistoryCellID";
    BSSpeechHistoryCellViewIOS* cell = [tableView dequeueReusableCellWithIdentifier:historyCellID];
    if (!cell) {
        cell  = [[BSSpeechHistoryCellViewIOS alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:historyCellID];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
    }

    BSSpeechTimerModel* model = [self.speechHistoryLogic speechTimerAtHindex:indexPath.row atHistoryIndex:indexPath.section];
    [cell populateFromTimerModel:model];
    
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

#pragma mark - Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    BSSpeechTimerModel* model = [self.speechHistoryLogic speechTimerAtHindex:indexPath.row atHistoryIndex:indexPath.section];
    if (model) {
        return [BSSpeechHistoryCellViewIOS estimateHeightFromTimerModel:model];
    }
    return 44;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    BSSpeechTimerModel* model = [self.speechHistoryLogic speechTimerAtHindex:indexPath.row atHistoryIndex:indexPath.section];
    if (model) {
        return [BSSpeechHistoryCellViewIOS estimateHeightFromTimerModel:model];
    }
    return 44;
}


#pragma mark Action Handlers

-(void) onClearButtonTapped:(id) sender
{
    UIAlertController* alertCtrl = [UIAlertController alertControllerWithTitle:NSLocalizedString(@"Clear speech history?",@"Speech History clear prompt") message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    [alertCtrl addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"No, don't clear.",@"Speech History clear prompt") style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        // nothing
    }]];
    [alertCtrl addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"Remove all records.",@"Speech History clear prompt") style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
        UITableView* tableView = self.tableView;
        id<UITableViewDataSource> dataSource = tableView.dataSource;
        NSInteger sections = [dataSource numberOfSectionsInTableView:tableView];
        [self.speechHistoryLogic deleteAllHistoryItems];
        [tableView deleteSections:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, sections)] withRowAnimation:UITableViewRowAnimationAutomatic];
    }]];
    
    UIPopoverPresentationController* alertPopover = alertCtrl.popoverPresentationController;
    if (alertPopover) {
        if ([sender isKindOfClass:[UIBarButtonItem class]]) {
            alertPopover.barButtonItem = sender;
        } else if([sender isKindOfClass:[UIView class]]) {
            alertPopover.sourceView = sender;
        }
    }
    [self presentViewController:alertCtrl animated:YES completion:nil];
}


-(void) onExportButtonTapped:(id) sender
{
    if (![MFMailComposeViewController canSendMail]) {
        UIAlertController* alertCtrl = [UIAlertController alertControllerWithTitle:NSLocalizedString(@"Cannot send e-mail",@"Speech history export") message:NSLocalizedString(@"You will need to configure e-mail in your device.",@"Speech history export") preferredStyle:UIAlertControllerStyleAlert];
        [alertCtrl addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"OK",@"Speech history export") style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
            // nothing
        }]];
        [self presentViewController:alertCtrl animated:YES completion:nil];
        return;
    }

    UIBarButtonItem* clearButton = self.clearButton;
    UIBarButtonItem* composeButton = self.composeButton;
    clearButton.enabled = NO;
    composeButton.enabled = NO;
    NSDictionary* reportFactories = @{
        @"csv": [BSSpeechReportFactoryCSV new],
        @"html": [BSSpeechReportFactoryHTML new]
    };
    [self.speechHistoryLogic generateReportWithFactories:reportFactories completionHandler:^(NSDictionary<id,BSSpeechHistoryReport *> *reports, NSError *errorOrNil) {
        clearButton.enabled = YES;
        composeButton.enabled = YES;
                
        MFMailComposeViewController* mailComposer = [MFMailComposeViewController new];
        mailComposer.mailComposeDelegate = self;
        [mailComposer setSubject:NSLocalizedString(@"Speech History",@"speech history e-mail subject")];
        [mailComposer setMessageBody:reports[@"html"].reportText  isHTML:YES];
        [mailComposer addAttachmentData:[reports[@"csv"].reportText dataUsingEncoding:NSUTF8StringEncoding] mimeType:@"text/csv" fileName:@"speech_history.csv"];
        [mailComposer setToRecipients:reports[@"html"].mailRecipients];
        [self presentViewController:mailComposer animated:YES completion:nil];
    }];
    
}


#pragma mark MFMailComposeViewControllerDelegate

- (void)mailComposeController:(MFMailComposeViewController*)controller didFinishWithResult:(MFMailComposeResult)result error:(NSError*)error
{
    [self dismissViewControllerAnimated:YES completion:nil];
}


@end
