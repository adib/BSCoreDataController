//
//  BSSpeechConfigWindowControllerOSX.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-08-13.
//
//

#import <Cocoa/Cocoa.h>

@protocol BSSpeechConfigLogicAnalytics;

@interface BSSpeechConfigWindowControllerOSX : NSWindowController
- (IBAction)addSpeechType:(id)sender;
- (IBAction)removeSelectedSpeechType:(id)sender;
- (IBAction)editSelectedSpeechType:(id)sender;
@property (weak) IBOutlet NSTableView *speechTypeTableView;

@property (nonatomic,strong) NSManagedObjectContext* managedObjectContext;

@property (nonatomic, strong) id<BSSpeechConfigLogicAnalytics> analytics;

@end
