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

- (void)setContentView:(NSView *)aView
{
	if ([_childContentView isEqualTo:aView]) {
		return;
    }
	
	NSRect bounds = [self frame];
	bounds.origin = NSZeroPoint;
    
    NSBox* frameView = [super contentView];
    if (!frameView) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        NSBox* (^createContainerBox)() = ^{
            NSBox* box = [[NSBox alloc] initWithFrame:bounds];
            box.boxType = NSBoxCustom;
            box.borderType = NSNoBorder;
            box.borderWidth = 0;
            box.cornerRadius = [params[@"defaultWindowShadowRadius"] floatValue];
            box.borderColor = [NSColor clearColor];
            box.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
            return box;
        };

        frameView = createContainerBox();
        frameView.fillColor = params[@"timerWindowBackgroundColor"];
        
        [super setContentView:frameView];
    }
    
    if(_childContentView) {
        [_childContentView removeFromSuperview];
    }
	_childContentView = aView;
	[_childContentView setFrame:[self contentRectForFrameRect:bounds]];
	[_childContentView setAutoresizingMask:NSViewWidthSizable | NSViewHeightSizable];
	[frameView addSubview:_childContentView];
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

@end
