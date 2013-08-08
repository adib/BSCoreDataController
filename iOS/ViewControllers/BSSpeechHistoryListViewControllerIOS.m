//
//  BSSpeechHistoryListViewControllerIOS.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-07-13.
//
//

#import "BSSpeechHistoryListViewControllerIOS.h"
#import "BSSpeechHistoryLogic.h"
#import "BSSpeechHistoryCellViewIOS.h"
#import "SpeechTimerConstants.h"

@interface BSSpeechHistoryListViewControllerIOS ()

@end

@implementation BSSpeechHistoryListViewControllerIOS

-(void) timerAdded:(NSNotification*) notification
{
    [self.tableView reloadData];
}

-(void) documentAvailable:(NSNotification*) notification
{
    [self.tableView reloadData];
}

#pragma NSObject

+(NSString*) speechHistoryItemCellName
{
    return @"speechHistoryItemCellName";
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    
    UINavigationItem* navigationItem = self.navigationItem;
    UIBarButtonItem* clearButton = [[UIBarButtonItem alloc]  initWithBarButtonSystemItem:UIBarButtonSystemItemTrash target:self action:@selector(onClearButtonTapped:)];
    UIBarButtonItem* composeButton = [[UIBarButtonItem alloc]  initWithBarButtonSystemItem:UIBarButtonSystemItemCompose target:self action:@selector(onExportButtonTapped:)];

    navigationItem.leftBarButtonItem = clearButton;
    navigationItem.rightBarButtonItem = composeButton;
    
    UITableView* tableView = self.tableView;
    [tableView registerClass:[BSSpeechHistoryCellViewIOS class] forCellReuseIdentifier:[[self class] speechHistoryItemCellName]];
    
    // Uncomment the following line to preserve selection between presentations.
    // self.clearsSelectionOnViewWillAppear = NO;
 
    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
    // self.navigationItem.rightBarButtonItem = self.editButtonItem;
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(timerAdded:) name:BSSpeechHistoryLogicTimerAddedNotification object:self.speechHistoryLogic];
    [nc addObserver:self selector:@selector(documentAvailable:) name:BSSpeechTimerDocumentAvailableNotification object:nil];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark NSObject
/*
+(instancetype) new
{
    BSSpeechHistoryListViewControllerIOS* ctrl = [[self alloc] init];
    //ctrl.restorationClass = self;
    //ctrl.restorationIdentifier = NSStringFromClass(self);
    return ctrl;
}*/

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
    [coder encodeObject:self.speechHistoryLogic forKey:@"speechHistoryLogic"];
}

-(void)decodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super decodeRestorableStateWithCoder:coder];
    self.speechHistoryLogic = [coder decodeObjectForKey:@"speechHistoryLogic"];
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return self.speechHistoryLogic.countOfHistoryLabels;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [self.speechHistoryLogic countOfSpeechTimersAtHistoryIndex:section];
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
    BSSpeechHistoryCellViewIOS *cell = [tableView dequeueReusableCellWithIdentifier:[[self class] speechHistoryItemCellName] forIndexPath:indexPath];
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
    // Navigation logic may go here. Create and push another view controller.
    /*
     <#DetailViewController#> *detailViewController = [[<#DetailViewController#> alloc] initWithNibName:@"<#Nib name#>" bundle:nil];
     // ...
     // Pass the selected object to the new view controller.
     [self.navigationController pushViewController:detailViewController animated:YES];
     */
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

#pragma mark Action Handlers

-(void) onClearButtonTapped:(id) sender
{
    // TODO
}

-(void) onExportButtonTapped:(id) sender
{
    // TODO
}



#pragma mark UIViewControllerRestoration

+ (UIViewController *) viewControllerWithRestorationIdentifierPath:(NSArray *)identifierComponents coder:(NSCoder *)coder
{
    NSString* identifier = [identifierComponents lastObject];
    Class cls = NSClassFromString(identifier);
    if (cls) {
        return [cls new];
    }
    return nil;
}

@end
