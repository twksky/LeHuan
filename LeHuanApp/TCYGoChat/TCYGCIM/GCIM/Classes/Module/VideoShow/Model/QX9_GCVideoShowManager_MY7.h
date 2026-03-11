//
//  QX9_GCVideoShowManager_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/7/5.
//

#import <Foundation/Foundation.h>
//#import "GKVideoCell.h"
#import "QX9_GCBaseVideoCell_MY7.h"
#import "GKVideoScrollView.h"

NS_ASSUME_NONNULL_BEGIN



@interface QX9_GCVideoShowManager_MY7 : NSObject

@property (nonatomic, strong) NSMutableArray *dataSource;

@property (nonatomic, weak) QX9_GCBaseVideoCell_MY7 *currentCell;
@property (nonatomic,strong)GKVideoScrollView *portraitScrollView;

- (void)stopCurrentCellPlay;

- (void)startCurrentPlay;

- (void)reloadData;

@end

NS_ASSUME_NONNULL_END
