//
//  GCAccostListModel.m
//  AFBrowser
//
//  Created by pst on 2022/5/13.
//

#import "GCAccostListModel.h"

#import "AttributedStringCommon.h"


@implementation GCAccostItemModel


- (CGFloat)cellHeight
{
    if (self.type == GCAccostTypeVoice ) {
        return 40+100+10;
    }else if(self.type == GCAccostTypePicture){
        return 40+100+10;
    }
    else if(self.type == GCAccostTypeWord){
        CGFloat maxTextWidth = Screen_W /2.0f;
        
        if (_content.length <= 0) {
            _wordSize = CGSizeMake(0, 36);
        }else{
            CGSize size = [AttributedStringCommon sizeWithText:_content font:Fnt(12) maxSize:CGSizeMake(maxTextWidth, CGFLOAT_MAX)];
            CGFloat textWidth = size.width +2;
            CGFloat textH = 36;
            if (size.height > textH) {
                textH = size.height+2;
            }
            _wordSize = CGSizeMake(textWidth, textH);
        }
        
       // CGFloat offsetY = 12;
        
        
       // CGFloat topY = 10;
        //CGFloat titleH = 20;
        
        //CGFloat title_cor_Y = 10;
       
        CGFloat cH = _wordSize.height + 40 + 10+40;
        
        return cH;
        
    }
    
    
    return 90;
}



@end


@implementation GCAccostListModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"pickup": [GCAccostItemModel class],
    };
}

@end
