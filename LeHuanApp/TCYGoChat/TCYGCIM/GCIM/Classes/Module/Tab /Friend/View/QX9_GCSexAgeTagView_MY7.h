//
//  GCSexAgeTagView.h
//  GCIM
//
//  Created by HuanZheng on 2022/1/14.
//

#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, GCSexTagType) {
    GCSexTagTypeMale,   //男
    GCSexTagTypeFemale, //女
};

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCSexAgeTagView_MY7 : UIView

/// 设置样式和内容
/// @param sexType 性别
/// @param age 年龄
- (void)reloadViewWithSexType:(GCSexTagType)sexType age:(NSString *)age;

@end

NS_ASSUME_NONNULL_END
