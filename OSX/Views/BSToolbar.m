//
//  BSToolbar.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 05-04-14.
//  Copyright (c) 2014 Basil Salad Software. All rights reserved.
//

#import "BSToolbar.h"

@implementation BSToolbar


-(void)validateVisibleItems
{
    // validate custom toolbar items.
    // http://stackoverflow.com/questions/4473662/how-to-force-nstoolbar-validation
    for (NSToolbarItem *toolbarItem in self.visibleItems) {
        SEL action = toolbarItem.action;
        id target = toolbarItem.target;
        if (target) {
            if ([target respondsToSelector:action] && [target respondsToSelector:@selector(validateToolbarItem:)]) {
                BOOL valid = [target validateToolbarItem:toolbarItem];
                [toolbarItem setEnabled:valid];
            }
        } else {
            NSResponder *responder = toolbarItem.view;
            do {
                if ([responder respondsToSelector:action] && [responder respondsToSelector:@selector(validateToolbarItem:)]) {
                    BOOL valid = [responder validateToolbarItem:toolbarItem];
                    [toolbarItem setEnabled:valid];
                    break;
                }
            } while ((responder = [responder nextResponder]));
        }
    }
}
@end
