//
//  GCGiftIMView.h
//  GCGift
//
//  Created by xqh on 2022/1/29.
//

#import <UIKit/UIKit.h>
#import <GCPublic/GCPublic.h>

NS_ASSUME_NONNULL_BEGIN
@class GCGiftModel;
@interface QX9_GCGiftIMView_MY7 : UIView

@property (nonatomic, strong) NSArray <GCGiftModel *> *dataSource;

@property (nonatomic, strong) GCGiftModel * _Nullable selectedModel;

@property (nonatomic, copy) void(^didSelectIMGiftHandler)(GCGiftModel *model);
@property (nonatomic, copy) void(^didSrollIndexIMGiftHandler)(NSInteger index);

- (void)setDataSource:(NSArray *)dataSource andBageType:(GCGiftBagType)bagType;

@end


@interface GCGiftIMViewCollectionViewFlowLayout : UICollectionViewFlowLayout

/// 一页行显示多少列
@property (nonatomic) NSUInteger itemCountPerRow;
/// 一页显示多少行
@property (nonatomic) NSUInteger rowCount;

@property (strong, nonatomic) NSMutableArray *allAttributes;

@end

NS_ASSUME_NONNULL_END
