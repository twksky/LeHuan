//
//  HorseRaceLampModel.m
//  AFBrowser
//
//  Created by Apple on 2023/3/18.
//

#import "HorseRaceLampModel.h"

@implementation HorseRaceLampModel



- (CGFloat)widthForTitle{
    return [self.title boundingRectWithSize:CGSizeMake(CGFLOAT_MAX, CGFLOAT_MAX) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:14]} context:nil].size.width + 10;
}


- (CGFloat)width
{
    _width = [self widthForTitle] + 20;
    return _width;
}


@end
