//
//  GCHomeFilterLocationPickerview.h
//  GCPublic
//
//  Created by pst on 2022/2/12.
//
//  首页过滤所在地选择器
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHomeFilterLocationPickerview_MY7 : UIView
/**
 *  自定义初始化
 *  frame：frame
 *  selectString：选择的数据；
 */
- (instancetype)initWithFrame:(CGRect)frame province:(NSString *)province city:(NSString *)city;
/** 当前选中的省*/
@property (nonatomic, strong) NSString *province;
/** 当前选中的城市*/
@property (nonatomic, strong) NSString *city;
@end

NS_ASSUME_NONNULL_END
