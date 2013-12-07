//
//  BSSpeechTimerDisplayWindow.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 31-08-13.
//
//
#import "FoundationAdditions.h"
#import "BSUserInterfaceDefaults.h"
#import "BSSpeechTimerDisplayWindow.h"

@implementation BSSpeechTimerDisplayWindow
{
    NSView* _childContentView;
}

-(BOOL)canBecomeKeyWindow
{
    return YES;
}

-(BOOL)canBecomeMainWindow
{
    return YES;
}

- (BOOL)validateUserInterfaceItem:(id < NSValidatedUserInterfaceItem >)anItem
{
    SEL action = [anItem action];
    if (action == @selector(performClose:)) {
        return YES;
    }
    return [super validateUserInterfaceItem:anItem];
}


- (void)setContentView:(NSView *)aView
{
	if ([_childContentView isEqualTo:aView]) {
		return;
    }
	
	NSRect bounds = [self frame];
	bounds.origin = NSZeroPoint;
    
    NSBox* box = [super contentView];
    if (!box) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        CGFloat cornerRadius = [params[@"defaultWindowShadowRadius"] floatValue];
        box = [[NSBox alloc] initWithFrame:bounds];
        box.boxType = NSBoxCustom;
        box.borderType = NSNoBorder;
        box.borderWidth = 0;
        box.cornerRadius = cornerRadius;
        box.borderColor = [NSColor clearColor];
        box.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        box.fillColor = params[@"timerWindowBackgroundColor"];
        //box.contentViewMargins = NSMakeSize(cornerRadius/2, cornerRadius/2);
        box.contentViewMargins = NSZeroSize;
        
        [super setContentView:box];
    }
    NSView* contentView = box.contentView;
    
    if(_childContentView) {
        [_childContentView removeFromSuperview];
    }
	_childContentView = aView;
	[_childContentView setFrame:[self contentRectForFrameRect:bounds]];
	[_childContentView setAutoresizingMask:NSViewWidthSizable | NSViewHeightSizable];
	[contentView addSubview:_childContentView];
}

//
// contentView
//
// Returns the child of our frame view instead of our frame view.
//
- (NSView *)contentView
{
	return _childContentView;
}


-(void)performClose:(id)sender
{
    id<NSWindowDelegate> delegate = self.delegate;
    if ([delegate respondsToSelector:@selector(windowShouldClose:)]) {
        if (![delegate windowShouldClose:self]) {
            return;
        }
    }
    [self close];
}
@end
