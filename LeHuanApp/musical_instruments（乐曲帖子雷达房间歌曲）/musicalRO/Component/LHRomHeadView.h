//
//  LHRomHeadView.h
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface LHRomHeadView : UIView

@property (strong, nonatomic) IBOutlet UIView *view;

@property (weak, nonatomic) IBOutlet UIImageView *zantingIMG;
@property (weak, nonatomic) IBOutlet UIImageView *cdIMG;
@property (weak, nonatomic) IBOutlet UILabel *name;
@property (weak, nonatomic) IBOutlet UIView *CDView;

@property (weak, nonatomic) IBOutlet UILabel *lh_name;

@property (nonatomic, assign) int lh_musicID;

@end

NS_ASSUME_NONNULL_END
