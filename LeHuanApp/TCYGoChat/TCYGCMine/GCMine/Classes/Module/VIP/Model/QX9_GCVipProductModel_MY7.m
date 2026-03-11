//
//  GCVipProductModel.m
//  GCMine
//
//  Created by Apple on 2023/4/7.
//

#import "QX9_GCVipProductModel_MY7.h"

@implementation QX9_GCVipProductModel_MY7


+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"aId" : @"id",};
}


- (NSString *)tagText
{
    if(_tagText.length >0) return _tagText;
    
    if(_type == 1){
        _tagText = @"推荐";
    }else if(_type == 2){
        _tagText = @"超值优惠";
    }else{
        _tagText = @"";
    }
    return _tagText;
}


/// 计算size
- (CGFloat)sizeForTagWidth {
    
    
    if(_tagText == nil || _tagText.length == 0){
        return 0;
    }
    
    CGSize size = [_tagText boundingRectWithSize:CGSizeMake(140, 20) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading attributes:@{NSFontAttributeName : [UIFont systemFontOfSize:12]} context:nil].size;
    
    return size.width + 20;

}


- (CGFloat)tagWidth
{
    if(_tagWidth <= 0){
        _tagWidth = [self sizeForTagWidth];
    }
    return _tagWidth;
}

@end
