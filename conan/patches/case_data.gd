class_name CaseData
extends RefCounted

const CLUES := {
	"appointment": ["Cuộc hẹn lúc 21:02", "Điện thoại gốc của Takeda: ‘Tôi đến lối sau nhà ga rồi. Tôi mang túi nâu.’ Mizuno trả lời: ‘Đợi tôi một chút.’ Tin nhắn xác nhận cuộc hẹn, chưa chứng minh ai gây án."],
	"original": ["47 giây bị cắt", "Bản gốc tại tiệm Aoki: Sasaki hỏi địa chỉ, được Takeda chỉ sang tòa bên cạnh rồi rời đi. Sau đó Takeda đợi một người mặc áo khoác tối màu. Góc khuất vụ án không nằm trong tầm camera."],
	"alibis": ["Hai ngoại phạm độc lập", "Cảnh sát đối chiếu: Sasaki xuất hiện liên tục ở quầy cửa hàng 21:03–21:09. Aoki xuất hiện liên tục ở quầy tiệm ảnh trong cùng thời gian. Bóng đen vào ngõ lúc 21:04, chạy ra lúc 21:07."],
	"screenshot": ["Lời hủy hẹn chưa được xác thực", "Mizuno đưa ảnh chụp tin nhắn ‘Tôi bận, không đến được’. Trên cuộc trò chuyện gốc trong điện thoại Takeda không có tin này. Đây là mâu thuẫn cần điều tra, không tự động chứng minh ảnh giả."],
	"route": ["Đường chạy và chiếc túi", "Hai camera được đồng bộ bằng xe vệ sinh chạy qua liên tiếp. Bóng đen mang túi nâu vào nhà xe. Mizuno bước ra sau đó, không áo khoác và không túi. Bản ghi liên tục không có người khác vào hoặc ra."],
	"exit": ["Nhà xe chỉ có một lối sử dụng", "Cảnh sát kiểm tra cửa sau: niêm phong cũ còn nguyên. Cửa sổ có song cố định. Bản ghi từ trước khi bóng đen vào cho thấy nhà xe không có người; không ai khác đi qua cửa."],
	"bag": ["Vật chứng trong tủ nhà xe", "Túi nâu được xác nhận thuộc về Takeda, áo khoác tối màu và tài liệu điều tra được tìm thấy trong tủ cuối nhà xe. Tài liệu nêu Mizuno phụ trách nội dung cho tài khoản từ thiện giả. Động cơ giải thích hành vi; camera và vật chứng xác định hành trình."]
}
const WITNESS_QUIZZES := {
	"aoki": [
		"camera_gap",
		"old_photo",
		"shared_source",
		"cropped_chart"
	],
	"sasaki": [
		"causal_claim",
		"discount_anchor",
		"selection_bias",
		"voice_clone"
	],
	"mizuno": [
		"charity_accounts",
		"otp_reverse",
		"message_gap",
		"citation_check"
	]
}
const TOTAL_QUESTIONS := 12
const REQUIRED_CORRECT := 8
const QUIZZES := {
	"camera_gap": {
		"question": "Trong một tọa đàm giả định tại Học viện Phụ nữ Việt Nam, diễn giả nói: “Nếu chỉ tăng số nữ lãnh đạo mà bỏ qua điều kiện tham gia thì chưa thể coi là đạt bình đẳng thực chất.” Clip 8 giây chỉ giữ đoạn “tăng số nữ lãnh đạo… chưa thể coi là đạt bình đẳng”, kèm tiêu đề “Diễn giả phản đối nữ giới lãnh đạo”. Kết luận nào có cơ sở nhất?",
		"options": [
			"Clip chứng minh diễn giả muốn giảm số nữ lãnh đạo.",
			"Tiêu đề đã biến nhận xét về điều kiện đạt bình đẳng thành lập trường phản đối nữ lãnh đạo.",
			"Chỉ cần khôi phục nguyên câu là chứng minh mọi quan điểm khác của diễn giả đều đúng."
		],
		"answer": 1,
		"explain": "Câu đầy đủ không phủ nhận việc tăng sự tham gia của phụ nữ; nó nói số lượng chưa phải điều kiện đủ. Có thể bác cách diễn giải của tiêu đề mà không mặc nhiên xác nhận mọi ý kiến khác của diễn giả."
	},
	"old_photo": {
		"question": "Một nhóm sinh viên nhận ảnh văn bản có logo Học viện Phụ nữ Việt Nam, ghi “DỰ THẢO phương án học bổng”, chưa có ngày áp dụng. Bài đăng đi kèm khẳng định: “Từ tháng sau, mọi sinh viên nữ đều được miễn học phí.” Chọn phát biểu SAI.",
		"options": [
			"Chữ “dự thảo” cho biết chính sách trong ảnh đã có hiệu lực với toàn bộ sinh viên.",
			"Logo và ảnh văn bản chưa đủ xác thực nguồn hoặc hiệu lực của nội dung.",
			"Cần đối chiếu văn bản hoàn chỉnh và thông báo chính thức về đối tượng, điều kiện, thời điểm áp dụng."
		],
		"answer": 0,
		"explain": "Dự thảo là phương án đang được đề xuất, không tự chứng minh đã được thông qua. Học bổng cũng không đồng nghĩa mọi sinh viên được miễn học phí. Tình huống này không mô tả chính sách thực tế của Học viện."
	},
	"shared_source": {
		"question": "Trong một tình huống giả định, ba trang cộng đồng nói một câu lạc bộ sinh viên tại Học viện dùng quỹ sai mục đích. Cả ba đều dẫn lại một tài khoản ẩn danh; chưa công bố sổ quỹ, chứng từ hay phản hồi của câu lạc bộ. Đánh giá nào hợp lý nhất?",
		"options": [
			"Ba bài đăng là ba nguồn xác minh độc lập, đủ kết luận câu lạc bộ sai phạm.",
			"Nguồn ẩn danh thì nội dung chắc chắn sai, không cần kiểm tra nữa.",
			"Đây vẫn chủ yếu là một cáo buộc; cần đối chiếu hồ sơ và nguồn độc lập trước khi kết luận."
		],
		"answer": 2,
		"explain": "Nhiều nơi đăng lại một lời cáo buộc không tạo ra nhiều bằng chứng độc lập. Nguồn ẩn danh không tự chứng minh thật hoặc giả; thiếu hồ sơ cũng chưa chứng minh có sai phạm."
	},
	"cropped_chart": {
		"question": "Một khảo sát giả định tại Học viện ghi nhận 40/100 sinh viên được hỏi đăng ký hoạt động cộng đồng đầu kỳ và 45/100 cuối kỳ. Bài truyền thông viết “Tỷ lệ tham gia tăng 5%, nhờ chiến dịch nên ý thức chính trị của toàn bộ sinh viên đã cải thiện”. Nhận xét nào chính xác nhất?",
		"options": [
			"Tỷ lệ tăng 5 điểm phần trăm, tương đương tăng tương đối 12,5%; số liệu này chưa chứng minh nguyên nhân hay ý thức của toàn bộ sinh viên.",
			"Tăng từ 40% lên 45% chính là tăng tương đối 5%, nên toàn bộ kết luận đã được chứng minh.",
			"Chỉ cần có 100 người trả lời là có thể khẳng định ý thức chính trị của mọi sinh viên."
		],
		"answer": 0,
		"explain": "45%−40% = 5 điểm phần trăm; mức tăng tương đối là 5/40 = 12,5%. Đăng ký hoạt động không trực tiếp đo ý thức chính trị, và so sánh trước–sau chưa tách được tác động của chiến dịch."
	},
	"causal_claim": {
		"question": "Một địa phương giả định vừa mở lớp kỹ năng số cho phụ nữ vừa nâng cấp mạng và tăng số điểm hỗ trợ việc làm. Sau đó tỷ lệ phụ nữ có việc làm tăng. Bài đăng nói “100% mức tăng là nhờ lớp kỹ năng số”. Dữ liệu bổ sung nào giúp đánh giá khẳng định này tốt nhất?",
		"options": [
			"Lời kể của một học viên thành công, được chính đơn vị tổ chức lựa chọn.",
			"Dữ liệu trước–sau ở nhóm tương đồng không học lớp, cùng thông tin về thay đổi hạ tầng và cơ hội việc làm.",
			"Số lượt thích bài đăng và số ảnh chụp tại lễ khai giảng."
		],
		"answer": 1,
		"explain": "Nhiều thay đổi diễn ra đồng thời nên chưa thể quy toàn bộ kết quả cho lớp học. Nhóm so sánh tương đồng giúp kiểm tra các giải thích khác; vẫn phải xem cách chọn nhóm và các khác biệt ban đầu."
	},
	"discount_anchor": {
		"question": "Một infographic giả định ghi nữ giới giữ 30/100 vị trí lãnh đạo năm trước và 40/200 vị trí năm nay, rồi kết luận “Số nữ lãnh đạo tăng nên tỷ lệ đại diện nữ cũng tăng”. Chọn phát biểu SAI.",
		"options": [
			"Số vị trí do nữ giới đảm nhiệm tăng từ 30 lên 40.",
			"Tỷ lệ đại diện nữ giảm từ 30% xuống 20%.",
			"Tỷ lệ đại diện nữ tăng vì số nữ lãnh đạo tăng thêm 10 người."
		],
		"answer": 2,
		"explain": "Phải xét cả tử số và mẫu số. Số lượng tăng nhưng tổng số vị trí tăng nhanh hơn, khiến tỷ lệ giảm. Các con số riêng này chưa đủ đánh giá mọi mặt của bình đẳng giới."
	},
	"selection_bias": {
		"question": "Một tài khoản mở bình chọn về chính sách xã hội trong nhóm vốn thường phản đối chính sách đó. Có 900/1.000 người tự nguyện trả lời “không đồng ý”. Bài đăng kết luận “90% người dân cả nước phản đối”. Lỗ hổng quan trọng nhất là gì?",
		"options": [
			"Cách chọn nhóm và việc tự nguyện trả lời có thể khiến mẫu không đại diện cho người dân cả nước.",
			"Khảo sát đủ 1.000 người thì tự động đại diện cho cả nước, bất kể lấy mẫu thế nào.",
			"Còn 100 người không phản đối nên kết quả 900/1.000 chắc chắn bị bịa."
		],
		"answer": 0,
		"explain": "Tỷ lệ 90% chỉ mô tả người đã tham gia bình chọn. Nhóm có khuynh hướng sẵn và người tự chọn tham gia có thể tạo lệch mẫu; tăng số người không tự loại bỏ lệch đó."
	},
	"voice_clone": {
		"question": "Trước một buổi thảo luận chính sách của sinh viên, một đoạn âm thanh có giọng giống cán bộ trường lan truyền, kêu gọi tẩy chay một hoạt động. Chưa có bản gốc; người đăng nói “tôi nhận từ người quen”. Cách xử lý nào có cơ sở nhất?",
		"options": [
			"Giọng giống người thật và được chia sẻ nhiều thì đủ xác nhận là lời phát biểu thật.",
			"Tìm bản ghi đầy đủ, xác minh qua đầu mối đã biết và đối chiếu phản hồi; chưa gán lời nói cho cá nhân khi thiếu căn cứ.",
			"Vì có công nghệ giả giọng nên mọi đoạn ghi âm liên quan chính trị đều là giả."
		],
		"answer": 1,
		"explain": "Giọng giống và mức độ lan truyền chưa xác thực nguồn. Khả năng giả giọng cũng không chứng minh đoạn này là giả. Cần kiểm tra nguồn gốc, ngữ cảnh và thông tin xác nhận độc lập."
	},
	"charity_accounts": {
		"question": "Một nhóm mạng xã hội kêu gọi hỗ trợ phụ nữ vùng lũ, báo đã thu 100 triệu đồng. Họ đưa hóa đơn mua hàng 60 triệu nhưng chưa có sao kê đầy đủ hay biên bản bàn giao. Kết luận nào có cơ sở nhất?",
		"options": [
			"40 triệu còn lại chắc chắn đã bị chiếm đoạt.",
			"Một hóa đơn thật là đủ chứng minh toàn bộ 100 triệu đã đến người cần hỗ trợ.",
			"Chưa đối chiếu đủ dòng tiền và việc bàn giao; cần thêm hồ sơ trước khi kết luận."
		],
		"answer": 2,
		"explain": "Hóa đơn, dòng tiền và việc bàn giao trả lời những câu hỏi khác nhau. Thiếu hồ sơ chưa chứng minh chiếm đoạt, nhưng cũng chưa đủ bảo đảm toàn bộ khoản quyên góp đã được dùng đúng."
	},
	"otp_reverse": {
		"question": "Một trang Facebook tự nhận hỗ trợ sinh viên Học viện gửi đường dẫn đăng ký học bổng. Trang có HTTPS, logo trường, biết đúng tên em và yêu cầu OTP ngân hàng để “xác minh người nhận”. Chọn phát biểu SAI.",
		"options": [
			"Đúng tên và logo chưa chứng minh người gửi thuộc nhà trường.",
			"HTTPS cùng thông tin cá nhân chính xác đủ bảo đảm an toàn để cung cấp OTP ngân hàng.",
			"Nên kiểm tra qua đầu mối chính thức đã biết, thay vì chỉ dùng số điện thoại do trang đó cung cấp."
		],
		"answer": 1,
		"explain": "HTTPS bảo vệ kết nối tới một trang, không chứng minh danh tính người vận hành. Tên và logo có thể bị sao chép hoặc thu thập. Không cung cấp OTP ngân hàng để nhận học bổng."
	},
	"message_gap": {
		"question": "Trong tranh luận về một chính sách hỗ trợ phụ nữ, tài khoản A nói: “Báo cáo chưa tách tác động của chính sách khỏi thay đổi kinh tế.” Tài khoản B đáp: “Ai nghi ngờ báo cáo này đều chống quyền lợi phụ nữ.” Đánh giá nào hợp lý nhất?",
		"options": [
			"B chưa trả lời vấn đề về bằng chứng; phê bình cách đánh giá chính sách không tự đồng nghĩa phản đối mục tiêu hỗ trợ phụ nữ.",
			"B đã chứng minh báo cáo đúng bằng cách xác định động cơ của người phản biện.",
			"Vì B công kích A nên mọi số liệu trong báo cáo chắc chắn sai."
		],
		"answer": 0,
		"explain": "Gán động cơ không giải quyết câu hỏi về quan hệ nhân quả. Cũng không được kết luận báo cáo sai chỉ vì người bảo vệ nó lập luận kém; phải kiểm tra số liệu và phương pháp riêng."
	},
	"citation_check": {
		"question": "Một bài do AI viết cho thảo luận về bình đẳng giới trích “nghiên cứu 2.000 nữ sinh, kết quả tăng 30%”. Đường dẫn lại mở một bài chỉ khảo sát 40 sinh viên, không nêu con số 30%. Cách xử lý nào đúng nhất?",
		"options": [
			"Có tên tác giả và năm xuất bản nên vẫn dùng các con số mà AI đưa ra.",
			"Lỗi dẫn nguồn chứng minh mọi nghiên cứu về bình đẳng giới đều thiếu tin cậy.",
			"Chưa dùng các con số 2.000 và 30%; tìm bản nghiên cứu gốc phù hợp rồi kiểm tra đối tượng, cách đo và kết quả."
		],
		"answer": 2,
		"explain": "Nguồn dẫn không hỗ trợ khẳng định đã nêu. Cần đối chiếu đúng tài liệu và nội dung gốc; không chuyển từ lỗi dẫn nguồn của một bài sang bác bỏ cả một lĩnh vực nghiên cứu."
	}
}
const OBJECTS := [
	{"id":"mori", "title":"Mori Kogoro", "pos":Vector2(480,288)},
	{"id":"phone", "title":"Vị trí điện thoại rơi", "pos":Vector2(1432,584)},
	{"id":"camera", "title":"Tiệm ảnh Aoki · Camera gốc", "pos":Vector2(1302,285)},
	{"id":"store", "title":"Cửa hàng · Kiểm tra ngoại phạm", "pos":Vector2(226,657)},
	{"id":"mizuno", "title":"Mizuno Ren · Cộng tác viên", "pos":Vector2(922,658)},
	{"id":"route", "title":"Camera đầu ngõ · Đường chạy", "pos":Vector2(1457,658)},
	{"id":"exit", "title":"Lối sau nhà xe · Niêm phong", "pos":Vector2(1508,847)},
	{"id":"garage", "title":"Nhà xe · Kiểm tra tủ", "pos":Vector2(1385,994)},
	{"id":"board", "title":"Mori · Bảng suy luận", "pos":Vector2(864,742)}
]
const GOALS := [
	["Nhận hồ sơ vụ án", "Gặp Mori trước quán cà phê, phía tây bắc.", "mori"],
	["Tiếng rung dưới tán cây", "Kiểm tra vị trí điện thoại rơi ở ngõ sau nhà ga.", "phone"],
	["Đoạn phim kết thúc quá sớm", "Tìm bản camera gốc tại tiệm ảnh Aoki.", "camera"],
	["Kiểm tra lời buộc tội", "Đối chiếu ngoại phạm tại cửa hàng tiện lợi.", "store"],
	["Người có cuộc hẹn", "Kiểm tra lời khai và ảnh tin nhắn của Mizuno.", "mizuno"],
	["Lần theo chiếc túi nâu", "Đối chiếu camera đầu ngõ bằng một sự kiện chung.", "route"],
	["Có lối ra nào khác?", "Kiểm tra phía sau nhà xe ở khu phố cũ.", "exit"],
	["Tìm vật chứng bị giấu", "Vào nhà xe và kiểm tra dãy tủ cuối phòng.", "garage"],
	["Ghép lại sự thật", "Trở lại bảng suy luận cùng Mori.", "board"],
	["Đừng để tin giả tiếp tục lan", "Đính chính bằng nguồn xác nhận và bảo vệ riêng tư.", "board"]
]
