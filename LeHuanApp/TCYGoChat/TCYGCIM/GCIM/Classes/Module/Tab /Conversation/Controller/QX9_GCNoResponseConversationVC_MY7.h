//
//  QX9_GCNoResponseConversationViewController_MY7.h
//  GCIM
//
//  Created by Apple on 2023/10/25.
//

#import "GCBaseTableViewController.h"
#import <GCPublic/QX9_GCSafeMutableArray_MY7.h>

NS_ASSUME_NONNULL_BEGIN


@interface QX9_GCNoResponseConversationVC_MY7 : GCBaseTableViewController

@property (nonatomic, strong)QX9_GCSafeMutableArray_MY7 *unreadDataArray;

@property (nonatomic ,copy)void(^backHandler)(void);

@end

NS_ASSUME_NONNULL_END
