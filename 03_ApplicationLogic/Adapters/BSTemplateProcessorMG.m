//
//  BSTemplateProcessorMG.m
//  SpeechTimerHD
//
//  Created by Sasmito Adibowo on 22/4/20.
//  Copyright © 2020 Basil Salad Software. All rights reserved.
//

#import "BSTemplateProcessorMG.h"
#import "MGTemplateEngine.h"
#import "ICUTemplateMatcher.h"

@interface BSTemplateProcessorMG()

// TODO: Move away from MGTemplateEngine

@property (nonatomic, readonly) MGTemplateEngine* templateEngine;

@end

@implementation BSTemplateProcessorMG


#pragma mark Properties

@synthesize templateEngine = _templateEngine;

- (MGTemplateEngine *)templateEngine {
    if(!_templateEngine) {
        _templateEngine = [MGTemplateEngine templateEngine];
        [_templateEngine setMatcher:[ICUTemplateMatcher matcherWithTemplateEngine:_templateEngine]];
    }
    return _templateEngine;
}

- (NSString *)processTemplateInFile:(NSURL *)file withVariables:(NSDictionary<NSString *,id> *)variables {
    return [self.templateEngine processTemplateInFileAtPath:[file path] withVariables:variables];
}

@end
