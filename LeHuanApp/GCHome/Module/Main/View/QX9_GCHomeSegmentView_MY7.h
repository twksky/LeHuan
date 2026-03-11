//
//  QX9_GCHomeSegmentView_MY7.h
//  GCHome
//
//  Created by Apple on 2024/3/11.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHomeSegmentView_MY7 : UIView

@property (nonatomic,copy)void(^itemClickBlk)(NSInteger index);


@property (nonatomic,copy)void(^searchHandler)(void);
- (void)reloadSegmentView:(NSInteger)index;
@end

NS_ASSUME_NONNULL_END
