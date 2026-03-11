//
//  GCReportCenterCollectionView.h
//  GCReport
//
//  Created by alfie on 2022/8/3.
//
//  举报中心/详情 展示图片的CollectionView

#import <UIKit/UIKit.h>

@class QX9_GCReportModel_MY7;

@interface QX9_GCReportCenterCollectionView_MY7 : UICollectionView  <UICollectionViewDelegate, UICollectionViewDataSource>

/// 绑定数据
- (void)attachData:(QX9_GCReportModel_MY7 *)data;

@end



