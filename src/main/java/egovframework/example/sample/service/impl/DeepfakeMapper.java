package egovframework.example.sample.service.impl;

import java.util.Map;
// import 경로를 변경했습니다 (4.x 버전 호환)
import org.egovframe.rte.psl.dataaccess.mapper.Mapper;

@Mapper("deepfakeMapper")
public interface DeepfakeMapper {

	/**
	 * 딥페이크 이력을 DB에 저장한다.
	 * @param map - 저장할 정보(파일명, 결과, 확률)
	 */
	void insertHistory(Map<String, Object> map) throws Exception;

}