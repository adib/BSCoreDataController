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
