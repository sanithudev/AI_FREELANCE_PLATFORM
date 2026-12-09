
USE ai_freelance_platform;
GO

CREATE INDEX idx_project_status ON Project(status);
CREATE INDEX idx_project_client ON Project(client_id);
CREATE INDEX idx_proposal_status ON Proposal(status);
CREATE INDEX idx_proposal_freelancer ON Proposal(freelancer_id);
CREATE INDEX idx_assignment_freelancer ON Assignment(freelancer_id);
CREATE INDEX idx_payment_status ON Payment(status);
CREATE INDEX idx_freelancer_availability ON Freelancer(availability, status);
CREATE INDEX idx_skill_category ON AISkill(category);
GO

PRINT 'Indexes created successfully by Member 1';
GO
