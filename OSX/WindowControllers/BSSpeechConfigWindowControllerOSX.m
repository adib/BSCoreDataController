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

#import "BSSpeechConfigWindowControllerOSX.h"

// TODO: use NSFormatter to convert time interval to string values.

@interface BSSpeechConfigWindowControllerOSX () <NSTextFieldDelegate,NSTableViewDelegate>
@property (strong) IBOutlet NSArrayController *speechTypeListArrayController;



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
    
    // TODO: set _editingEnabled based on whether the feature was enabled.
    _editingEnabled = YES;

    // NSArrayController will take care of context merges.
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

#pragma mark NSTextFieldDelegate


- (void)controlTextDidEndEditing:(NSNotification *)aNotification
{
    NSControl* sender = aNotification.object;
    NSInteger row = [self.speechTypeTableView rowForView:sender];
    if (row >= 0) {
        [[NSNotificationQueue defaultQueue] enqueueNotification:[NSNotification notificationWithName:BSSpeechTypeModifiedNotification object:self] postingStyle:NSPostWhenIdle];
    }
}

#pragma mark Action Handlers

- (IBAction)addSpeechType:(id)sender
{
    [self.speechTypeListArrayController add:sender];
    [[NSNotificationQueue defaultQueue] enqueueNotification:[NSNotification notificationWithName:BSSpeechTypeModifiedNotification object:self] postingStyle:NSPostWhenIdle];
}

- (IBAction)removeSelectedSpeechType:(id)sender
{
    [self.speechTypeListArrayController remove:sender];
    [[NSNotificationQueue defaultQueue] enqueueNotification:[NSNotification notificationWithName:BSSpeechTypeModifiedNotification object:self] postingStyle:NSPostWhenIdle];
}

- (IBAction)editSelectedSpeechType:(id)sender
{
    NSTableView* tableView = self.speechTypeTableView;
    [tableView editColumn:[tableView selectedColumn] row:[tableView selectedRow] withEvent:nil select:YES];
}
@end
