//
//  BSSpeechHistoryListWindowControllerOSX.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-08-13.
//
//

#import <Cocoa/Cocoa.h>

// ---
@class BSSpeechHistoryLogic;
// ---

@interface BSSpeechHistoryListWindowControllerOSX : NSWindowController
-(IBAction)mailSpeechHistory:(id)sender;

@property (nonatomic,weak) BSSpeechHistoryLogic* speechHistoryLogic;
- (IBAction)exportSpeechHistory:(id)sender;

-(IBAction)removeAllHistoryItems:(id)sender;

@property(nonatomic,readonly) NSManagedObjectContext* managedObjectContext;

@end
