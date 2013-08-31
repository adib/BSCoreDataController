//
//  BSAppDelegate.m
//  SpeechTimerScaffold
//
//  Created by Sasmito Adibowo on 22-06-13.
//
//
#import <QuartzCore/QuartzCore.h>

#import "BSSpeechTimerScaffoldAppDelegate.h"
#import "BSSpeechTimerDisplayWindow.h"

@interface BSSpeechTimerScaffoldAppDelegate ()

@property (nonatomic,strong) NSWindow* transparentWindow;

@property (nonatomic,strong) NSPanel* transparentPanel;

@end

@implementation BSSpeechTimerScaffoldAppDelegate

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification
{
    // Insert code here to initialize your application
}

#pragma mark Action Handlers

-(IBAction) showTransparentWindow:(id) sender
{
    NSWindow* window = [[BSSpeechTimerDisplayWindow alloc] initWithContentRect:NSMakeRect(30,30,300,200) styleMask:NSBorderlessWindowMask|NSResizableWindowMask backing:NSBackingStoreBuffered defer:YES];
    //[window setBackgroundColor:[[NSColor blackColor] colorWithAlphaComponent:0.6]];
    //window.backgroundColor = [[NSColor whiteColor] colorWithAlphaComponent:0.8];
    // window.backgroundColor = [NSColor clearColor];
    [window setAlphaValue:1.0];

    //window.al
    [window setOpaque:NO];
    [window setMovableByWindowBackground:YES];

    NSView* contentView = window.contentView;
    NSView* colorView = [NSView new];
    colorView.translatesAutoresizingMaskIntoConstraints = YES;
    colorView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    colorView.frame = contentView.bounds;
    NSView* rootView = contentView;
    for (; ; ) {
        NSView* parentView = rootView.superview;
        if (parentView) {
            rootView = parentView;
        } else {
            break;
        }
    }
    
    NSLog(@"Root view: %@",rootView);
    [contentView setWantsLayer:YES];
    [contentView addSubview:colorView];
    
    
    CIFilter* constantColorFilter = [CIFilter filterWithName:@"CIConstantColorGenerator"];
    [constantColorFilter setDefaults];
    CIColor* whiteOverlayColor = [CIColor colorWithRed:1 green:1 blue:1 alpha:0.9f];
    [constantColorFilter setValue:whiteOverlayColor forKey:@"inputColor"];

    CIFilter* hatchedScreenFilter = [CIFilter filterWithName:@"CIHatchedScreen"];
    [hatchedScreenFilter setDefaults];
    [hatchedScreenFilter setValue:@(-160) forKey:@"inputAngle"];
    [hatchedScreenFilter setValue:@(2) forKey:@"inputWidth"];
    [hatchedScreenFilter setValue:@(0) forKey:@"inputSharpness"];

    CIFilter* blurFilter = [CIFilter filterWithName:@"CIDiscBlur"];
    [blurFilter setDefaults];
    [blurFilter setValue:@(2) forKey:@"inputRadius"];
    
    CIFilter* bloomFilter = [CIFilter filterWithName:@"CIBloom"];
    [bloomFilter setDefaults];
    
    CIFilter* gloomFilter = [CIFilter filterWithName:@"CIGloom"];
    [gloomFilter setDefaults];
    
    CIFilter* colorControlsFilter = [CIFilter filterWithName:@"CIColorControls"];
    [colorControlsFilter setDefaults];
    [colorControlsFilter setValue:@(0.1f) forKey:@"inputBrightness"];

    colorView.backgroundFilters = @[constantColorFilter,hatchedScreenFilter,blurFilter,bloomFilter,gloomFilter,colorControlsFilter];
    
    
    [window makeKeyAndOrderFront:nil];
    self.transparentWindow = window;
}


-(IBAction)showTransparentPanel:(id)sender
{
    NSPanel* panel = [[NSPanel alloc]
                      initWithContentRect:NSMakeRect(200.0, 200.0, 300, 200)
                      styleMask:NSBorderlessWindowMask | NSHUDWindowMask
                      backing:NSBackingStoreBuffered defer:YES];
    
    [panel makeKeyAndOrderFront:nil];
    self.transparentPanel = panel;
}
@end
