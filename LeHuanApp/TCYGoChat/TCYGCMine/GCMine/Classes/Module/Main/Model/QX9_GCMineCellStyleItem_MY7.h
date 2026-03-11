//
//  QX9_GCMineCellStyleItem_MY7.h
//  GCMine
//
//  Created by Apple on 2023/11/1.
//

#import <Foundation/Foundation.h>
#import "QX9_GCMineHeader_MY7.h"
NS_ASSUME_NONNULL_BEGIN



@interface QX9_GCMineCellStyleItem_MY7 : NSObject
@property (nonatomic, assign)QXMineCellStyle style;
@property (nonatomic, assign)CGFloat height;
@property (nonatomic, assign)BOOL hiddenCell;
@property (nonatomic, strong)NSArray *lists;

- (CGFloat)cellHeight;
@end

NS_ASSUME_NONNULL_END
