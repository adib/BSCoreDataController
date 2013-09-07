//
//  BSLookupTextField.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 07-09-13.
//
//

#import "FoundationAdditions.h"
#import "BSLookupTextField.h"

@interface BSLookupTextField ()

@property (nonatomic,strong,readonly) NSWindow* lookupWindow;
@property (nonatomic,strong,readonly) NSScrollView* lookupScrollView;

@property (nonatomic,strong,readonly) NSMenu* lookupMenu;

@end

@implementation BSLookupTextField

/*
- (id)initWithFrame:(NSRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code here.
    }
    return self;
}

- (void)drawRect:(NSRect)dirtyRect
{
	[super drawRect:dirtyRect];
	
    // Drawing code here.
}
 */

-(void)complete:(id)sender
{
    //    [NSMenu popUpContextMenu:self.lookupMenu withEvent:nil forView:self withFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]];
    NSRect bounds = self.bounds;
    BSDebugLog(@"Lookup");
    [self.lookupMenu popUpMenuPositioningItem:nil atLocation:NSMakePoint(0, bounds.size.height) inView:self];
}

#pragma mark Property Access

@synthesize lookupWindow = _lookupWindow;
@synthesize lookupScrollView = _lookupScrollView;

@synthesize lookupMenu = _lookupMenu;

-(NSMenu *)lookupMenu
{
    if (!_lookupMenu) {
        _lookupMenu = [[NSMenu alloc] initWithTitle:@"Lookup Menu"];
        [_lookupMenu addItemWithTitle:@"Blah" action:nil keyEquivalent:@""];
        [_lookupMenu addItemWithTitle:@"Blah2" action:nil keyEquivalent:@""];
    }
    return _lookupMenu;
}
@end
