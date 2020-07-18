//
//  BSSpeechConfigWindowControllerOSX.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-08-13.
//
//

#import <Cocoa/Cocoa.h>

@interface BSSpeechConfigWindowControllerOSX : NSWindowController
- (IBAction)addSpeechType:(id)sender;
- (IBAction)removeSelectedSpeechType:(id)sender;
- (IBAction)editSelectedSpeechType:(id)sender;
@property (weak) IBOutlet NSTableView *speechTypeTableView;

@property (nonatomic,strong) NSManagedObjectContext* managedObjectContext;

@end
