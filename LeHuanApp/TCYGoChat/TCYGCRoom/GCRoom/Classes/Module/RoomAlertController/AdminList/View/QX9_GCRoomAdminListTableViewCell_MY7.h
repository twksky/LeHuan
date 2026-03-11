//
//  GCRoomAdminListTableViewCell.h
//  AFBrowser
//
//  Created by pst on 2022/6/23.
//

#import <UIKit/UIKit.h>
@class QX9_GCRoomAdminListModel_MY7;
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRoomAdminListTableViewCell_MY7 : UITableViewCell

/* data */
@property(nonatomic,strong)QX9_GCRoomAdminListModel_MY7 *model;

//点击取消管理员回调
@property (nonatomic, copy) void(^cancelAdminActionHandler)(QX9_GCRoomAdminListModel_MY7 *resultModel);
@end

NS_ASSUME_NONNULL_END
