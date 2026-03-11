//
//  GCImageMessageTableViewCell.m
//  GCIM
//
//  Created by alfie on 2022/1/18.
//

#import "QX9_GCImageMessageTableViewCell_MY7.h"

@implementation QX9_GCImageMessageTableViewCell_MY7

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        // 图片
        _imgView = [UIImageView new];
        _imgView.contentMode = UIViewContentModeScaleAspectFill;
        _imgView.layer.cornerRadius = CornerRadius_Medium;
        _imgView.layer.masksToBounds = YES;
        [self.boxView addSubview:_imgView];
        
        //布局
        [_imgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0).priority(MASLayoutPriorityDefaultLow);
            make.width.offset(96);
            make.height.offset(134);
        }];
    }
    return self;
}


#pragma mark - 绑定数据
- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    [super attachData:data atIndexPath:indexPath];
    
    if (data.msgType == GCMessageType_Image_fen) {
        
        [_imgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0).priority(MASLayoutPriorityDefaultLow);
            make.width.offset(104);
            make.height.offset(104);
        }];
        
        self.imgView.image = [GCIMModuleService imageNamed:@"im_chat_fen_click_bg"];
        self.clickImgView.image = [GCIMModuleService imageNamed:@"im_chat_fen_click"];
        self.clickLabel.text = @"点击阅后即焚";
        _clickImgView.hidden = NO;
        _clickLabel.hidden = NO;
        
        if (data.expireTime>0) {
            //data.expireTime是毫秒
            _exLabel.hidden = NO;
            // 将毫秒转换为秒
            NSTimeInterval timeInterval = data.expireTime / 1000.0;
            NSDate *expireDate = [NSDate dateWithTimeIntervalSince1970:timeInterval];
            
            // 格式化日期为 "MM/dd HH:mm:ss失效"
            NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
            formatter.dateFormat = @"MM/dd HH:mm:ss";
            NSString *dateString = [formatter stringFromDate:expireDate];
            self.exLabel.text = [NSString stringWithFormat:@"%@ 失效", dateString];
        }else{
            _exLabel.hidden = YES;
        }
        
        if (data.expireTime>0) {
            if ([data.content isKindOfClass:GCImagefenMessageContent.class]) {
                if(((GCImagefenMessageContent *)data.content).remoteUrl.length<=0){
                    self.imgView.image = [GCIMModuleService imageNamed:@"im_chat_fen_click_no_bg"];
                    self.clickImgView.image = [GCIMModuleService imageNamed:@"im_chat_fen_no_click"];
                    self.clickLabel.text = @"已焚毁";
                    self.exLabel.hidden = YES;
                }
                long long timestamp = (long long)([[NSDate date] timeIntervalSince1970] * 1000);
                if( data.expireTime>0 && (timestamp > data.expireTime) ){
                    self.imgView.image = [GCIMModuleService imageNamed:@"im_chat_fen_click_no_bg"];
                    self.clickImgView.image = [GCIMModuleService imageNamed:@"im_chat_fen_no_click"];
                    self.clickLabel.text = @"已失效";
                    self.exLabel.hidden = YES;
                }
            }
        }
        
        return;
    }
    _clickImgView.hidden = YES;
    _clickLabel.hidden = YES;
    _exLabel.hidden = YES;
    GCImageMessageContent *content = data.content;
    BOOL exists = [SDImageCache.sharedImageCache diskImageDataExistsWithKey:content.relativePath];
    NSString *url = exists ? content.relativePath : NoneNullString(content.remoteUrl);
    [self.imgView sd_setImageWithURL:[NSURL URLWithString:url] placeholderImage:[UIImage imageWithColor:UIColor.whiteColor]];
}

-(UIImageView *)clickImgView{
    if (_clickImgView == nil) {
        // 图片
        _clickImgView = [UIImageView new];
        _clickImgView.contentMode = UIViewContentModeScaleAspectFill;
        _clickImgView.layer.cornerRadius = CornerRadius_Medium;
        _clickImgView.layer.masksToBounds = YES;
        [self.imgView addSubview:_clickImgView];
        
        //布局
        [_clickImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(20);
            make.centerX.offset(0);
            make.width.offset(40);
            make.height.offset(40);
        }];
    }
    return _clickImgView;
}
-(UILabel *)clickLabel{
    if (_clickLabel == nil) {
        //
        _clickLabel = [UILabel new];
        _clickLabel.textColor = [UIColor whiteColor];
        _clickLabel.font = [UIFont systemFontOfSize:12];
        _clickLabel.textAlignment = NSTextAlignmentCenter;
        [self.imgView addSubview:_clickLabel];
        
        //布局
        [_clickLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(60);
            make.centerX.offset(0);
            make.left.right.offset(0);
            make.height.offset(16);
        }];
    }
    return _clickLabel;
}
-(UILabel *)exLabel{
    if (_exLabel == nil) {
        //
        _exLabel = [UILabel new];
        _exLabel.textColor = [UIColor whiteColor];
        _exLabel.font = [UIFont systemFontOfSize:10];
        _exLabel.textAlignment = NSTextAlignmentCenter;
        _exLabel.backgroundColor = [UIColor colorWithRed:0 green:0 blue:0 alpha:0.24];
        [self.imgView addSubview:_exLabel];
        
        //布局
        [_exLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.offset(0);
            make.centerX.offset(0);
            make.left.right.offset(0);
            make.height.offset(20);
        }];
    }
    return _exLabel;
}

@end
