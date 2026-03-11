//
//  GCSignView.h
//  GCMine
//
//  Created by Yufei on 2022/1/15.
//
// 性别年龄  土豪等级 魅力等级 贵族等级 展示

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger,GCSignViewType)
{
    GCSignViewTypeAgeMale, ///<年龄 男
    GCSignViewTypeAgeFemale, ///<年龄 女
    GCSignViewTypeRich, ///<财力等级
    GCSignViewTypeFavorite, ///<魅力等级
    GCSignViewTypeNoble, ///<贵族等级
    
///特殊处理的展示
    //灰度
    GCSignViewTypeRichGray, ///<财力等级
    GCSignViewTypeFavoriteGray, ///<魅力等级
    
    //大图
    GCSignViewTypeRichBig, ///<财力等级
    GCSignViewTypeFavoriteBig, ///<魅力等级
};

@interface QX9_GCSignView_MY7 : UIButton

/// 点击回调
@property (nonatomic, copy) void(^clickBlk)(GCSignViewType type);


/// 默认显示等级，如果显示非等级，通过这个设置
@property (nonatomic, copy) NSString * showText;
/// 设置标签显示
/// @param type 类型
/// @param level 文字
/// @param iconUrl 贵族图标，其他不设置
- (void)setDataWithType:(GCSignViewType)type level:(NSString *)level iconUrl:(NSString *)iconUrl;

/// 显示图片
/// @param type 类型
/// @param level 等级
+ (UIImage *)getSignImgWithType:(GCSignViewType)type level:(NSString *)level;

/// 显示魅力、富豪等级 44*44图片
/// @param type 类型
/// @param level 等级
+ (UIImage *)getWealthOrCharmWithType:(GCSignViewType)type level:(NSString *)level;


- (void)addTarget:(nullable id)target action:(SEL)action forControlEvents:(UIControlEvents)controlEvents __attribute__((unavailable("addTarget not available, call clickBlk instead")));
@end

NS_ASSUME_NONNULL_END
