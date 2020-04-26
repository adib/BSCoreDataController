//
//  BSBlockActionResponder.h
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 26/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN


@interface BSBlockActionResponder : UIResponder

@end


typedef void (^BSActionHandlerBlock)(id sender);


@interface UIBarButtonItem (BSBlockActionResponder)

- (instancetype)initWithBarButtonSystemItem:(UIBarButtonSystemItem)systemItem handler:(BSActionHandlerBlock) handler;

@end

NS_ASSUME_NONNULL_END
