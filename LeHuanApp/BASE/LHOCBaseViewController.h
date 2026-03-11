//
//  LHOCBaseViewController.h
//  LeHuanApp
//
//  Created by twksky on 2024/12/20.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface LHOCBaseViewController : UIViewController

@property (nonatomic, strong) UIView *basennn;
@property (nonatomic, strong) UILabel *basettt;

@property (nonatomic, strong) UIButton *basebbb;
@property (nonatomic, strong) UIButton *basenext;

-(void)fmakeTfunc:(NSString *)title;
-(void)fmakeClearTfunc:(NSString *)title;
-(void)lhBackFunc;



/** 主标题 */
@property (nonatomic, strong) UILabel *mainLab;
/** 副标题 */
@property (nonatomic, strong) UILabel *subLab;

-(void)configView;

@end

NS_ASSUME_NONNULL_END

