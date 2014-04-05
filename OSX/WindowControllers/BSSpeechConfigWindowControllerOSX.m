//
//  BSSpeechConfigWindowControllerOSX.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-08-13.
//
//
#import "FoundationAdditions.h"
#import "CoreDataAdditions.h"
#import "AppKitAdditions.h"
#import "SpeechTimerConstants.h"
#import "BSSpeechTimerDataController.h"
#import "BSSpeechType.h"
#import "BSFeatureManager.h"

#import "BSSpeechConfigWindowControllerOSX.h"

// TODO: use NSFormatter to convert time interval to string values.

@interface BSSpeechConfigWindowControllerOSX () <NSTextFieldDelegate,NSTableViewDelegate,NSUserInterfaceValidations>
@property (strong) IBOutlet NSArrayController *speechTypeListArrayController;

@property (weak) IBOutlet NSToolbarItem *addSpeechTypeToolbarItem;
@property (weak) IBOutlet NSToolbarItem *editSpeechTypeToolbarItem;
@property (weak) IBOutlet NSToolbarItem *deleteSpeechTypeToolbarItem;
@property (weak) IBOutlet NSToolbar *toolbar;

@end

@implementation BSSpeechConfigWindowControllerOSX {
    BOOL _editingEnabled;
}

+(id)new
{
    BSSpeechConfigWindowControllerOSX* ctrl = [[self alloc] initWithWindowNibName:@"BSSpeechConfigWindowControllerOSX"];
    return ctrl;
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}


-(void) reload:(id) sender
{
    [self.speechTypeListArrayController fetch:sender];
}


-(void) customSpeechTypesFeatureEnabled:(BOOL) enabled
{
    if (enabled) {
        self.addSpeechTypeToolbarItem.toolTip = NSLocalizedString(@"Adds a new speech type", @"Tooltip");
        self.editSpeechTypeToolbarItem.toolTip = NSLocalizedString(@"Modifies the currently selected speech type", @"Tooltip");
        self.deleteSpeechTypeToolbarItem.toolTip = NSLocalizedString(@"Removes the currently selected speech type", @"Tooltip");
    } else {
        self.addSpeechTypeToolbarItem.toolTip = NSLocalizedString(@"Adds a new speech type (Purchase)", @"Tooltip");
        self.editSpeechTypeToolbarItem.toolTip = NSLocalizedString(@"Modifies the currently selected speech type (Purchase)", @"Tooltip");
        self.deleteSpeechTypeToolbarItem.toolTip = NSLocalizedString(@"Removes the currently selected speech type (Purchase)", @"Tooltip");
    }
    //self.addSpeechTypeToolbarItem.enabled = enabled;
    //self.editSpeechTypeToolbarItem.enabled = enabled;
    //self.deleteSpeechTypeToolbarItem.enabled = enabled;
    _editingEnabled = enabled;
}

#pragma mark Notification Handlers

-(void) coreDataControllerStoresDidChange:(NSNotification*) notification
{
    if ([notification.object managedObjectContext] != self.managedObjectContext) {
        return;
    }
    [self reload:self];
}


-(void) dataAvailable:(NSNotification*) notification
{
    BSSpeechTimerDataController* ctrl = notification.object;
    self.managedObjectContext = ctrl.managedObjectContext;
    [self reload:self];
}

-(void) featureValidation:(NSNotification*) notification
{
    NSDictionary* userInfo = notification.userInfo;
    if ([BSSpeechTimerInAppCustomSpeechTypesProductID isEqual:userInfo[BSFeatureIDKey]]) {
        [self customSpeechTypesFeatureEnabled:[userInfo[BSFeatureValidKey] boolValue]];
        [self.speechTypeTableView reloadData]; // need reload to set the text fields editability
    }
}


#pragma mark NSWindowController

- (id)initWithWindow:(NSWindow *)window
{
    self = [super initWithWindow:window];
    if (self) {
        // Initialization code here.
    }
    return self;
}

- (void)windowDidLoad
{
    [super windowDidLoad];
    
    // Implement this method to handle any initialization after your window controller's window has been loaded from its nib file.
    NSNotificationCenter* nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(coreDataControllerStoresDidChange:) name:BSCoreDataControllerStoresDidChangeNotification object:nil];
    [nc addObserver:self selector:@selector(dataAvailable:) name:BSSpeechTimerDataAvailableNotification object:nil];
    [nc addObserver:self selector:@selector(featureValidation:) name:BSFeatureValidationNotification object:nil];
    
    _editingEnabled = NO;
#ifdef BETA_VERSION
    [self customSpeechTypesFeatureEnabled:YES];
#else
    [[BSFeatureManager defaultInstance] validateFeature:BSSpeechTimerInAppCustomSpeechTypesProductID purchaseInteractionOption:BSPurchaseInteractionOptionNone completionHandler:^(BOOL featureValid) {
        [self customSpeechTypesFeatureEnabled:featureValid];
    }];
#endif // BETA_VERSION
}


#pragma mark NSTableViewDelegate

- (BOOL)tableView:(NSTableView *)tableView shouldEditTableColumn:(NSTableColumn *)tableColumn row:(NSInteger)row;
{
    return NO;
}

- (void)tableView:(NSTableView *)tableView didAddRowView:(NSTableRowView *)rowView forRow:(NSInteger)row
{
    NSInteger numberOfColumns = rowView.numberOfColumns;
    for (NSInteger i = 0; i<numberOfColumns; i++) {
        NSTableCellView* cellView = [rowView viewAtColumn:i];
        [cellView.textField setEditable:_editingEnabled];
    }
}

- (void)tableViewSelectionDidChange:(NSNotification *)aNotification
{
    [self.toolbar validateVisibleItems];
    // [self.toolbar validate];
}

#pragma mark NSTextFieldDelegate


- (void)controlTextDidEndEditing:(NSNotification *)aNotification
{
    NSControl* sender = aNotification.object;
    NSInteger row = [self.speechTypeTableView rowForView:sender];
    if (row >= 0) {
        [[NSNotificationQueue defaultQueue] enqueueNotification:[NSNotification notificationWithName:BSSpeechTypeModifiedNotification object:self] postingStyle:NSPostWhenIdle];
    }
}

#pragma mark NSUserInterfaceValidations

- (BOOL)validateUserInterfaceItem:(id < NSValidatedUserInterfaceItem >)anItem
{
    SEL action = [anItem action];
    if (action == @selector(editSelectedSpeechType:) || action == @selector(removeSelectedSpeechType:)) {
        NSInteger selectedIndex = [self.speechTypeTableView selectedRow];
        return selectedIndex >= 0;
    }
    return YES;
}

- (BOOL)validateToolbarItem:(NSToolbarItem *)theItem
{
    return [self validateUserInterfaceItem:theItem];
}

#pragma mark Action Handlers

- (IBAction)addSpeechType:(id)sender
{
    NSString* const feature = BSSpeechTimerInAppCustomSpeechTypesProductID;
    void (^handler)(BOOL) = ^(BOOL featureValid){
        [[BSWebTracker defaultInstance] trackName:BSAnalyticsParameterSpeechTypeEditMode content:[NSString stringWithFormat:@"%@:%@",feature,@(featureValid)] term:@"add"];

        if (!featureValid) {
            return;
        }
        
        NSArrayController* arrayController = self.speechTypeListArrayController;
        [arrayController add:sender];
        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
            NSTableView* tableView = self.speechTypeTableView;
            NSInteger selectedRow  = [tableView selectedRow];
            if (selectedRow >= 0) {
                [tableView scrollRowToVisible:selectedRow];
                [tableView editColumn:[tableView selectedColumn] row:selectedRow withEvent:nil select:YES];
            }
        }];
        
        [[NSNotificationQueue defaultQueue] enqueueNotification:[NSNotification notificationWithName:BSSpeechTypeModifiedNotification object:self] postingStyle:NSPostWhenIdle];
    };
#ifdef BETA_VERSION
    handler(YES);
#else
    [[BSFeatureManager defaultInstance] validateFeature:BSSpeechTimerInAppCustomSpeechTypesProductID purchaseInteractionOption:BSPurchaseInteractionOptionPromptToPurchase completionHandler:handler];
#endif
}

- (IBAction)removeSelectedSpeechType:(id)sender
{
    NSString* const feature = BSSpeechTimerInAppCustomSpeechTypesProductID;
    void(^handler)(BOOL) = ^(BOOL featureValid){
        [[BSWebTracker defaultInstance] trackName:BSAnalyticsParameterSpeechTypeEditMode content:[NSString stringWithFormat:@"%@:%@",feature,@(featureValid)] term:@"remove"];
        if (!featureValid) {
            return;
        }
        [self.speechTypeListArrayController remove:sender];
        [[NSNotificationQueue defaultQueue] enqueueNotification:[NSNotification notificationWithName:BSSpeechTypeModifiedNotification object:self] postingStyle:NSPostWhenIdle];
    };
#ifdef BETA_VERSION
    handler(YES);
#else
    [[BSFeatureManager defaultInstance] validateFeature:feature purchaseInteractionOption:BSPurchaseInteractionOptionPromptToPurchase completionHandler:handler];
#endif
}

- (IBAction)editSelectedSpeechType:(id)sender
{
    NSString* const feature = BSSpeechTimerInAppCustomSpeechTypesProductID;
    void(^handler)(BOOL) = ^(BOOL featureValid){
        [[BSWebTracker defaultInstance] trackName:BSAnalyticsParameterSpeechTypeEditMode content:[NSString stringWithFormat:@"%@:%@",feature,@(featureValid)] term:@"edit"];
        if (!featureValid) {
            return;
        }
        NSTableView* tableView = self.speechTypeTableView;
        NSInteger selectedRow = [tableView selectedRow];
        NSInteger selectedColumn = [tableView selectedColumn];
        if (selectedRow < 0) {
            return;
        }
        [tableView editColumn:selectedColumn row:selectedRow withEvent:nil select:YES];
    };
#ifdef BETA_VERSION
    handler(YES);
#else
    [[BSFeatureManager defaultInstance] validateFeature:feature purchaseInteractionOption:BSPurchaseInteractionOptionPromptToPurchase completionHandler:handler];
#endif
}
@end
