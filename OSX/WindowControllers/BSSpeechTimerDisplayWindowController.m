//
//  BSSpeechTimerDisplayWindowController.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 25-08-13.
//
//
#import <QuartzCore/QuartzCore.h>
#import "FoundationAdditions.h"
#import "BSUserInterfaceDefaults.h"

#import "BSTimeIntervalView.h"

#import "BSSpeechTimerDisplayWindowController.h"

@interface BSSpeechTimerDisplayWindowController ()

@property (nonatomic,readonly) NSTextField* timerIndicatorGreenLabel;

@property (nonatomic,readonly,strong) BSTimeIntervalView* currentTimeView;

@end

@implementation BSSpeechTimerDisplayWindowController

- (id)initWithWindow:(NSWindow *)window
{
    self = [super initWithWindow:window];
    if (self) {
        
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        NSDictionary* layoutMetrics = [params layoutMetrics];
        
        NSView* view = window.contentView;
        NSView* currentTimeView = self.currentTimeView;
        
        NSDictionary* viewBindings = NSDictionaryOfVariableBindings(view,currentTimeView);
        [view addSubview:currentTimeView];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"|[currentTimeView]|" options:0 metrics:layoutMetrics views:viewBindings]];
        [view addConstraints:[NSLayoutConstraint constraintsWithVisualFormat:@"V:|[currentTimeView]|" options:0 metrics:layoutMetrics views:viewBindings]];
         

    }
    return self;
}


- (void)windowDidLoad
{
    [super windowDidLoad];
    
    /*
    // Implement this method to handle any initialization after your window controller's window has been loaded from its nib file.
    
     */
}

#pragma mark NSObject


+(instancetype) new
{
    BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
    
    CIFilter* contentLayerBackgroundColorFilter = [CIFilter filterWithName:@"CIConstantColorGenerator"];
    [contentLayerBackgroundColorFilter setDefaults];
    [contentLayerBackgroundColorFilter setValue:[[CIColor alloc] initWithColor:params[@"timerWindowBackgroundColor"]] forKey:@"inputColor"];

    NSRect contentRect = NSMakeRect(30,30,300,200);
    
    NSRect contentViewRect = contentRect;
    contentViewRect.origin = NSZeroPoint; // NSFullScreenWindowMask
    NSWindow* window = [[NSWindow alloc] initWithContentRect:contentRect styleMask:NSResizableWindowMask backing:NSBackingStoreBuffered defer:YES];
    window.backgroundColor = [NSColor clearColor];
    window.opaque = NO;
    
    window.movableByWindowBackground = YES;
    window.releasedWhenClosed = NO;
    
    NSBox* contentView = [NSBox new];
    contentView.wantsLayer = YES;
    contentView.boxType = NSBoxCustom;
    contentView.borderType = NSLineBorder;
    contentView.fillColor = params[@"timerWindowBackgroundColor"];
    contentView.cornerRadius = [params[@"defaultWindowShadowRadius"] floatValue];
    contentView.borderColor = params[@"timerWindowBackgroundColor"];
    
    CALayer* contentViewLayer = contentView.layer;
    contentViewLayer.masksToBounds = NO;
    window.contentView = contentView;
    return [[self alloc] initWithWindow:window];
}


#pragma mark Property Access

@synthesize timerIndicatorGreenLabel = _timerIndicatorGreenLabel;

-(NSTextField *)timerIndicatorGreenLabel
{
    if (!_timerIndicatorGreenLabel) {
        BSUserInterfaceDefaults* params = [BSUserInterfaceDefaults defaultInstance];
        _timerIndicatorGreenLabel = [[NSTextField alloc] initWithFrame:NSZeroRect];
    
    }
    return _timerIndicatorGreenLabel;
}

@synthesize currentTimeView = _currentTimeView;

-(BSTimeIntervalView *)currentTimeView
{
    if (!_currentTimeView) {
        _currentTimeView = [[BSTimeIntervalView alloc] initWithFrame:NSZeroRect];
        _currentTimeView.translatesAutoresizingMaskIntoConstraints = NO;
    }
    return _currentTimeView;
}
@end
