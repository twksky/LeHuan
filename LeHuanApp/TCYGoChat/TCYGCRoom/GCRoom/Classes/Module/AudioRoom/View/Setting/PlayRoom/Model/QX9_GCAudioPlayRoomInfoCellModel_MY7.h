//
//  GCAudioPlayRoomInfoCellModel.h
//  GCRoom
//
//  Created by pst on 2022/6/22.
//

#import <Foundation/Foundation.h>

// cell类型
typedef NS_ENUM(NSUInteger, GCAudioPlayRoomInfoCellType) {
    GCAudioPlayRoomInfoCellTypeNone,
    GCAudioPlayRoomInfoCellTypeName,       ///<房间名
    GCAudioPlayRoomInfoCellTypeStyle,       ///<房间类型
    GCAudioPlayRoomInfoCellTypeMic,       ///<自由上麦
    GCAudioPlayRoomInfoCellTypePrivacy,       ///<私密模式
    GCAudioPlayRoomInfoCellTypeAdmin,       ///<管理设置
};

//圆角类型
typedef NS_ENUM(NSUInteger, GCAudioPlayRoomInfoCellCornerType) {
    GCAudioPlayRoomInfoCellCornerTypeNone, ///<无圆角
    GCAudioPlayRoomInfoCellCornerTypeTop,       ///<上圆角
    GCAudioPlayRoomInfoCellCornerTypeBottom,       ///<下圆角
    GCAudioPlayRoomInfoCellCornerTypeBoth,       ///<上下都圆角
};

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAudioPlayRoomInfoCellModel_MY7 : NSObject
/* cellType */
@property(nonatomic,assign)GCAudioPlayRoomInfoCellType cellType;
/* 背景圆角 */
@property(nonatomic,assign)GCAudioPlayRoomInfoCellCornerType cornerType;
/* 主标题 */
@property(nonatomic,copy)NSString *title;
/* 副标题 */
@property(nonatomic,copy)NSString *desc;
/* 是否需要分割线 */
@property(nonatomic,assign)BOOL isLine;
/* switch开关 */
@property(nonatomic,assign)BOOL isSwitch;


@end

NS_ASSUME_NONNULL_END
