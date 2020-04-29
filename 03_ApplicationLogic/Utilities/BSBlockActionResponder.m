//
//  BSBlockActionResponder.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 26/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//
#import <objc/runtime.h>

#import "BSBlockActionResponder.h"


const char* const BSBlockActionResponderAssociationTag = "BSBlockActionResponderAssociationTag";


@interface BSBlockActionResponder()

-(void) handleAction:(id) sender;

@property (nonatomic, readonly) BSActionHandlerBlock handlerBlock;

@end


@implementation BSBlockActionResponder

-(instancetype) initWithActionHandler:(BSActionHandlerBlock) handler
{
    if (self = [super init]) {
        _handlerBlock = handler;
    }
    return self;
}

@synthesize handlerBlock = _handlerBlock;

-(void)handleAction:(id)sender
{
    self.handlerBlock(sender);
}

-(void)dealloc
{
    DDLogDebug(@"Action deallocated");
}

@end


#if TARGET_OS_IPHONE

@implementation UIBarButtonItem (BSBlockActionResponder)

- (instancetype)initWithBarButtonSystemItem:(UIBarButtonSystemItem)systemItem handler:(BSActionHandlerBlock) handler;
{
    BSBlockActionResponder* responder = [[BSBlockActionResponder alloc] initWithActionHandler:handler];
    if(self = [self initWithBarButtonSystemItem:systemItem target:responder action:@selector(handleAction:)]) {
        objc_setAssociatedObject(self, BSBlockActionResponderAssociationTag, responder, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return self;
}

@end

#endif


