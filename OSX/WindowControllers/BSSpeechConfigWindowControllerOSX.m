//
//  BSSpeechConfigWindowControllerOSX.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-08-13.
//
//
#import "FoundationAdditions.h"
#import "AppKitAdditions.h"

#import "BSSpeechType.h"

#import "BSSpeechConfigWindowControllerOSX.h"

// TODO: use NSFormatter to convert time interval to string values.

@interface BSSpeechConfigWindowControllerOSX ()
@property (strong) IBOutlet NSArrayController *speechTypeListArrayController;

@end

@implementation BSSpeechConfigWindowControllerOSX

+(id)new
{
    BSSpeechConfigWindowControllerOSX* ctrl = [[self alloc] initWithWindowNibName:@"BSSpeechConfigWindowControllerOSX"];
    return ctrl;
}

-(void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}


#pragma mark Notification Handlers

-(void) persistentStoreCoordinatorStoresDidChange:(NSNotification*) notification
{
    if (notification.object != [[self.document managedObjectContext] persistentStoreCoordinator]) {
        return;
    }
    
    [self.speechTypeListArrayController fetch:self];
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
    [nc addObserver:self selector:@selector(persistentStoreCoordinatorStoresDidChange:) name:NSPersistentStoreCoordinatorStoresDidChangeNotification object:nil];
}

/*
-(void)setDocument:(NSDocument *)document
{
    [super setDocument:document];
    NSArrayController* speechTypesCtrl = self.speechTypeListArrayController;
    NSManagedObjectContext* objectContext = [self managedObjectContext];
    speechTypesCtrl.sortDescriptors = [BSSpeechType defaultSortDescriptors];
    speechTypesCtrl.managedObjectContext = objectContext;
    speechTypesCtrl.automaticallyPreparesContent = objectContext != nil;
}
 */

- (IBAction)addSpeechType:(id)sender
{
    [self.speechTypeListArrayController add:sender];
}

- (IBAction)removeSelectedSpeechType:(id)sender
{
    [self.speechTypeListArrayController remove:sender];
}

- (IBAction)editSelectedSpeechType:(id)sender
{
    NSTableView* tableView = self.speechTypeTableView;
    [tableView editColumn:[tableView selectedColumn] row:[tableView selectedRow] withEvent:nil select:YES];
}
@end
