//
//  GCCreateAudioRoomModel.h
//  AFBrowser
//
//  Created by pst on 2022/4/21.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

//房间cell类型
typedef NS_ENUM(NSUInteger, GCCreateAudioRoomCellType) {
    GCCreateAudioRoomCellTypeNone,
    GCCreateAudioRoomCellTypeName,       ///房间名
    GCCreateAudioRoomCellTypeAccess,       ///房间权限
    GCCreateAudioRoomCellTypeImage,       ///房间背景图
};

@interface QX9_GCCreateAudioRoomModel_MY7 : NSObject

/* cellType */
@property(nonatomic,assign)GCCreateAudioRoomCellType cellType;
/* 表头 */
@property(nonatomic,copy)NSString *headerTitle;
/* 内容 */
@property(nonatomic,copy)NSString *data;
@end

NS_ASSUME_NONNULL_END
