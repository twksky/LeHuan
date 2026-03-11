//
//  GCWriteOffListModel.h
//  GCMine
//
//  Created by pst on 2022/5/31.
//
//  自定义model
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// cell入口类型
typedef NS_ENUM(NSUInteger, GCWriteOffListEnterType) {
    GCWriteOffListEnterTypeNone,
    GCWriteOffListEnterTypeIntegral,       ///<积分
    GCWriteOffListEnterTypeCoin,       ///<金币
    GCWriteOffListEnterTypeFamily,       ///<家族
};

@interface QX9_GCWriteOffListModel_MY7 : NSObject
/* type */
@property(nonatomic,assign)GCWriteOffListEnterType type;
/* 主标题 */
@property(nonatomic,copy)NSString *title;
/* 副标题 */
@property(nonatomic,copy)NSString *desc;
/* 入口标题 */
@property(nonatomic,copy)NSString *enter;
/* icon */
@property(nonatomic,copy)NSString *icon;
@end

NS_ASSUME_NONNULL_END
