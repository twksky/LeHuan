//
//  GCHomeFilterPickerviewModel.h
//  GCPublic
//
//  Created by pst on 2022/2/11.
//
//  首页过滤选择器弹窗数据model
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHomeFilterPickerviewModel_MY7 : NSObject
/** 数据源 */
@property (nonatomic, strong) NSMutableArray *dataSourceArr;
/** 选中的数据 */
@property (nonatomic, strong) NSString *selectString;
@end

NS_ASSUME_NONNULL_END
