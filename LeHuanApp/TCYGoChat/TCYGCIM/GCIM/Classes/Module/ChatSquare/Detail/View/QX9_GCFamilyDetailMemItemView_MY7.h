//
//  GCFamilyDetailMemItemView.h
//  GCIM
//
//  Created by Yufei on 2022/2/11.
//
// 成员项

#import <UIKit/UIKit.h>
#import <GCPublic/GCFamilyDetailModel.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCFamilyDetailMemItemView_MY7 : UIButton


/// 宽度
+ (CGFloat)itemViewWidth;
/// 设置成员数据
/// @param member 成员
- (void)setMemberInfo:(GCFamilyMemberModel *)member;

@end

NS_ASSUME_NONNULL_END
