//
//  BSContentFitButton.m
//  SpeechTimer2
//
//  Created by Sasmito Adibowo on 5/10/19.
//  Copyright © 2019 Basil Salad Software. All rights reserved.
//

#import "BSContentFitButton.h"

@implementation BSContentFitButton

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

-(CGSize) intrinsicContentSize {
    return self.titleLabel.intrinsicContentSize;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.titleLabel.preferredMaxLayoutWidth = self.titleLabel.frame.size.width;
}
@end
