//
//  LHRomSendBar.m
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

#import "LHRomSendBar.h"

@interface LHRomSendBar ()<UITextViewDelegate>

@end

@implementation LHRomSendBar

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/
- (void)awakeFromNib{
    [super awakeFromNib];
    self.tf.delegate = self;
    self.tf.onChange(^(){
        if (self.tf.text.length>0) {
            self.plabel.hidden = YES;
        }else{
            self.plabel.hidden = NO;
        }
    });
}

-(void)checkFunc{
    if (self.tf.text.length>0) {
        self.plabel.hidden = YES;
    }else{
        self.plabel.hidden = NO;
    }
}

@end
