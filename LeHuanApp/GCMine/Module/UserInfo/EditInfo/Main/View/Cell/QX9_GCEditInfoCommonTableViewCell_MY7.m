//
//  GCEditInfoCommonTableViewCell.m
//  AFBrowser
//
//  Created by pst on 2022/1/28.
//

#import "QX9_GCEditInfoCommonTableViewCell_MY7.h"
#import "GCPublic.h"



@interface QX9_GCEditInfoCommonTableViewCell_MY7 ()
/** 二维码 */
@property (nonatomic, strong) UIImageView *qrcodeImg;
@end

@implementation QX9_GCEditInfoCommonTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubviews];
    }
    return self;
}

#pragma mark -- UI

-(void)configSubviews{
    
    UIView *cornerView = self.cornerView;
    
    
    CGFloat lineOffsetX = 10;
    
    
    // CGFloat lineOffsetX = 10;
     CGFloat cornerOffsetX = 10;
    cornerView.frame = CGRectMake(cornerOffsetX, 0, Screen_W-cornerOffsetX*2, 50);
     
     [self.cornerView mas_makeConstraints:^(MASConstraintMaker *make) {
         make.top.offset(0);
         make.left.offset(cornerOffsetX);
         make.right.offset(-cornerOffsetX);
         make.height.equalTo(@(50));
         make.bottom.offset(0);
     }];
    
    
    // 主标题
    [self.mainLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(cornerView.mas_left).offset(12);
        make.centerY.equalTo(cornerView.mas_centerY);
    }];
    
   
   
    // 副标题
    [self.subLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-40);
        make.height.mas_equalTo(20);
        make.left.equalTo(self.mainLab.mas_right);
        make.centerY.equalTo(cornerView.mas_centerY);
    }];
    // 分割线
    [self.lineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(lineOffsetX);
        make.right.offset(-lineOffsetX);
        make.height.mas_equalTo(0.5);
        make.bottom.offset(0);
    }];
    // 箭头
    [self.arrowImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-16);
        make.centerY.equalTo(self.cornerView.mas_centerY);
        make.width.height.mas_equalTo(22);
    }];
    /*
    [cornerView addSubview:self.qrcodeImg];
    // 二维码
    [self.qrcodeImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-40);
        make.centerY.mas_equalTo(self.mainLab.mas_centerY);
        make.width.height.mas_equalTo(12);
    }];*/
    
    self.mainLab.textColor = Color(@"#333333");
    
}

#pragma mark -- 数据
-(void)setItemModel:(QX9_GCEditInfoItemModel_MY7 *)itemModel{
    [super setItemModel:itemModel];
    if (itemModel.itemType == GCEditInfoItemTypeQRCode) {
       
    }
    else{
      
    }
   
    if (itemModel.cornerType == 1) {

    }else if(itemModel.cornerType == 2){
        
    }else{

    }
    
}
#pragma mark -- lazy

/** qrcodeImg */
-(UIImageView *)qrcodeImg{
    if (!_qrcodeImg) {
        _qrcodeImg = [UIImageView new];
        _qrcodeImg.image = [UIImage imageNamed:@"mine_edit_info_qrcode"];
        
    }
    return _qrcodeImg;
}
@end
