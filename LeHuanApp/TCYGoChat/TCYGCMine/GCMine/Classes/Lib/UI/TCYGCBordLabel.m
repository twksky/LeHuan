//
//  GCBordLabel.m
//  GCMine
//
//  Created by Yufei on 2022/1/18.
//

#import "TCYGCBordLabel.h"

@implementation TCYGCBordLabel

- (void)drawTextInRect:(CGRect)rect
{
    CGSize shadowOffset = self.shadowOffset;
    UIColor *textColor = self.textColor;
    
    CGContextRef c = UIGraphicsGetCurrentContext();
    CGContextSetLineWidth(c, self.bordWidth?:1);
    CGContextSetLineJoin(c, kCGLineJoinRound);
    
    //描边颜色
    CGContextSetTextDrawingMode(c, kCGTextStroke);
    self.textColor = self.bordColor?:[UIColor whiteColor];
    [super drawTextInRect:rect];
    
    //文字颜色
    CGContextSetTextDrawingMode(c, kCGTextFill);
    self.textColor = textColor;
    self.shadowOffset = CGSizeMake(0, 0);
    [super drawTextInRect:rect];
    
    self.shadowOffset = shadowOffset;
}

@end
