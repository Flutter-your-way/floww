import {Request, Response} from "express";
import {logger} from "firebase-functions";
import {sendData} from "../common/api.error";
import {resolveExerciseVideo} from "../helpers/exercise.video.resolver";
import {exerciseVideoValidator} from "../validators/exercise.video.validator";

export const handleExerciseVideo = async (req: Request, res: Response) => {
  const request = exerciseVideoValidator.parse(req.body);
  const {response, track} = await resolveExerciseVideo(req.user.uid, request);
  sendData(res, response);
  await track().catch((error) =>
    logger.error("handleExerciseVideo: stats not recorded", {error}));
};
