//
//  GCMineUserLabelModel.h
//  AFBrowser
//
//  Created by pst on 2022/2/8.
//
//  用户标签列表model
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMineUserLabelItemModel_MY7 : NSObject
/** Id */
@property (nonatomic, assign) int64_t       labelId;
/** 标签名 */
@property (nonatomic, strong) NSString *name;
/** rank */
@property (nonatomic, assign) int64_t       rank;
/** color */
@property (nonatomic, strong) NSString *color;
@end

@interface QX9_GCMineUserLabelModel_MY7 : NSObject
@property (nonatomic,strong) NSMutableArray <QX9_GCMineUserLabelItemModel_MY7 *> *labels; //数组
@end

NS_ASSUME_NONNULL_END
